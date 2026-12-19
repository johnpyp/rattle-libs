# protoc-gen-rattle

Generate a Rattle crate from an existing proto3 API. This rule builds the [weather example](examples/weather.proto) and its [import](examples/station.proto).

```starlark
load("//lib/protobuf/codegen:defs.bzl", "rattle_proto_library")

rattle_proto_library(
    name = "weather_pb",
    srcs = ["weather.proto"],
    imports = ["station.proto"],
    grpc = True,
)
```

Add `:weather_pb`, `//lib/grpc/services:rattle_grpc_services` and `@rattle//library/std` to the caller. A method handle works as both a server route and a client stub. This example passes the HTTP/2 bytes directly between the two ends.

```rattle
#![dialect(Rust)]

use rattle_grpc_services::{Client, Router};
use weather_pb::sensors::v1::Station;
use weather_pb::weather::v1::{Query, Reading, WeatherMethods, reading};

fn main() -> rattle_grpc_services::Result<()> {
    let methods = WeatherMethods::new()?;
    let mut router = Router::new();
    router.unary(&methods.read, |_, query| {
        Ok(Reading {
            station: Some(Station { name: query.station, ..Station::default() }),
            result: Some(reading::Result::Temperature(17)),
            ..Reading::default()
        })
    })?;

    let mut server = router.server();
    let mut client = Client::new("weather.test");
    let query = Query { station: "Portland".into(), limit: None };
    let call = methods.read(&mut client, &query)?;
    server.receive(&mut &client.take_output()[..])?;
    client.receive(&mut &server.take_output()[..])?;

    let reading = call.response(&mut client)?.unwrap().message;
    assert_eq!(reading.station.unwrap().name, query.station);
    assert_eq!(reading.result, Some(reading::Result::Temperature(17)));
    Ok(())
}
```

Run [the example](examples/src/main.rt) with `bazelisk run //lib/protobuf/codegen/examples:forecast`. In a networked application, drive the [gRPC client and server](../../grpc/services/) with your transport and keep polling until the call completes.

## Build options

The rule accepts either `srcs` or a binary `descriptor`. Source builds use `/usr/bin/protoc` by default. Set `protoc` to an executable target to supply your own compiler. The import root defaults to the Bazel package directory. Set `proto_root = "proto"` for schemas under a `proto/` subdirectory. List dependencies in `imports`.

For builds without a host Protobuf installation, generate an import-complete descriptor set once and use `descriptor = "weather.pb"` in place of `srcs` and `imports`. The [example build](examples/BUILD.bazel) uses this form. Refresh its fixture from the workspace root with

```sh
(cd lib/protobuf/codegen/examples && protoc --include_imports --descriptor_set_out=weather.pb weather.proto)
```

Messages need only Serde and the standard library. The [protobuf codec](../README.md) provides `encode`, `decode` and reusable `Codec<T>` instances. Set `grpc = True` for service bindings. A target label such as `grpc = ":my_services"` selects a compatible runtime. Set `descriptor_set = True` to expose `FILE_DESCRIPTOR_SET` for `Reflection::from_descriptor_set`.

## Generated API

- A package becomes nested public modules. A nested declaration such as `sensors.v1.Station.Probe` becomes `sensors::v1::station::Probe`. Public fields and RPCs use snake case. Keywords get a trailing underscore. The original wire names and field numbers are preserved.
- Singular messages and explicit optional scalars use `Option<T>`. A real `oneof` becomes an optional payload enum. Recursive singular fields use `Box<T>` to break layout cycles. Repeated fields use `Vec<T>`, bytes use `rattle_serde::Bytes`, and maps use `BTreeMap<String, T>`. Integer and boolean keys use canonical text in memory and the declared wire type on the network.
- Enums use the first spelling of each number. Aliases and negative values have named constants. An open `Other(i32)` variant carries unknown and negative codes. Use `number()`, `from_number()`, `as_str_name()` and `from_str_name()` to convert.
- `WeatherMethods::new()?` builds shared codecs once. Use `with_limits(limits)` for custom budgets. Call `methods.watch(&mut client, &query)?` for a response stream. Call `methods.record(&mut client)?` or `methods.follow(&mut client)?` to send a request stream. The public method handles also support metadata, deadlines and individual route registration.
- Implement [WeatherServer](examples/src/server.rt) to register all four methods with `methods.router(service)?`. Server streaming uses an iterator of `RpcResult<Reading>`. Client streaming and bidirectional methods each create a fresh `Stream<Input, Output>` that handles messages, half-close, polling and cancellation.

## Plugin and library entry points

```sh
bazelisk build //lib/protobuf/codegen:protoc-gen-rattle
plugin="$PWD/bazel-bin/lib/protobuf/codegen/protoc-gen-rattle"
mkdir -p out
protoc -Ilib/protobuf/codegen/examples --plugin=protoc-gen-rattle="$plugin" \
    --rattle_out=grpc,descriptor_set:out weather.proto
```

Each invocation writes a single `lib.rt` with its transitive proto3 message types. Use `file=api.rt` to rename the output, `grpc=crate` for an embedded runtime, or omit `grpc` for messages only. Service generation follows the files requested from protoc. For a descriptor set, all included proto3 services are eligible.

The native `rattle_protobuf_codegen` library exposes `generate(bytes, &Options::default().grpc().descriptor_set())?` for a binary FileDescriptorSet and `process(bytes)?` for a binary CodeGeneratorRequest. The equivalent standalone invocation is `"$plugin" --descriptor-set --grpc --embed < weather.pb > lib.rt`. The smaller `rattle_protobuf_descriptor` library exposes the read-only subset of descriptor fields used for code generation and reflection.

## Generate a binding in memory

A build tool can inspect the generated source before publishing it. This example constructs a tiny descriptor set equivalent to `syntax = "proto3"` with an empty `Heartbeat` message in `health.v1`. In a project, pass the bytes from your descriptor build directly to `generate`.

```rattle
#![dialect(Rust)]

use rattle_protobuf::wire::Writer;
use rattle_protobuf_codegen::{Options, Result, generate};

fn main() -> Result<()> {
    let mut message = Writer::new();
    message.string(1, "Heartbeat")?;

    let mut file = Writer::new();
    file.string(1, "health.proto")?;
    file.string(2, "health.v1")?;
    file.bytes(4, message.as_slice())?;
    file.string(12, "proto3")?;

    let mut set = Writer::new();
    set.bytes(1, file.as_slice())?;
    let source = generate(set.as_slice(), &Options::default().descriptor_set())?;
    assert!(source.contains("pub struct Heartbeat"));
    assert!(source.contains("FILE_DESCRIPTOR_SET"));
    Ok(())
}
```

The generator takes a binary descriptor set, including all imports. This example depends on `//lib/protobuf/codegen:rattle_protobuf_codegen`, `//lib/protobuf:rattle_protobuf` and `@rattle//library/std`.

## Select methods for a unary-only client

A client builder can inspect a service descriptor without generating source. Reject a method if either side streams. Use the package and service name to form the gRPC route.

```rattle
#![dialect(Rust)]

use rattle_protobuf_descriptor::{Method, Service};

fn unary_routes(package: &str, service: &Service) -> Vec<String> {
    let name = if package.is_empty() {
        service.name.clone()
    } else {
        format!("{package}.{}", service.name)
    };
    service.methods.iter()
        .filter(|m| !m.client_streaming && !m.server_streaming)
        .map(|m| format!("/{name}/{}", m.name))
        .collect()
}

fn main() {
    let method = |name: &str, stream| Method {
        name: name.into(),
        input: ".weather.v1.Query".into(),
        output: ".weather.v1.Reading".into(),
        client_streaming: false,
        server_streaming: stream,
    };
    let service = Service {
        name: "Weather".into(),
        methods: vec![method("Read", false), method("Watch", true)],
    };
    let paths = unary_routes("weather.v1", &service);
    assert_eq!(paths, vec!["/weather.v1.Weather/Read".to_owned()]);
    assert_eq!(unary_routes("", &service), vec!["/Weather/Read".to_owned()]);
}
```

This inspection example needs only `//lib/protobuf/codegen:rattle_protobuf_descriptor` and `@rattle//library/std`. Given actual descriptor bytes, add `//lib/protobuf:rattle_protobuf` and call `rattle_protobuf::decode::<rattle_protobuf_descriptor::FileDescriptorSet>(bytes)?`. Each entry in `files` supplies its own `package` and `services`.

## Caveats / Unsupported

- Application types must use proto3. Proto2 and Editions types, groups and extension fields are unsupported. Supply protoc-compiled descriptors with fully qualified type references and all imports.
- Package names can contain up to 64 components. Distinct names such as `aB` and `a_b` can collide after conversion to Rattle identifiers. The generator reports these collisions.
- The [codec limits](../guide.md#schema-export-and-limits) apply during generation, including a 16 MiB cap on each plugin request, plugin response and descriptor set. Embedding descriptors increases the generated source size. `WeatherMethods::with_limits` affects RPC codecs only.
- Serde uses externally tagged payload enums and string map keys. ProtoJSON and special JSON representations for Google well-known types are unsupported.
- Ordinary decoding and typed gRPC calls skip unknown fields. Use [preserving codecs](examples/src/main.rt) for a relay. Retained unknown fields on repeated children follow their indices. See the [forwarding rules](../guide.md#forwarding-and-evolution) before reordering them.
- Reflection descriptors omit source locations and comments. They retain imported schemas and custom options, including metadata-only imports such as `descriptor.proto`. Review this data before exposing reflection to peers. Applications interpret custom options themselves.

## Verification

`bazelisk test //lib/protobuf/codegen/...` runs generator and compiled consumer tests without invoking protoc. The following targets bring their own pinned Linux x86-64 protoc and Python Protobuf peer.

```sh
bazelisk test //lib/protobuf/codegen/examples:interop_test //lib/protobuf/codegen/examples:weather_from_source
```

The [interoperability test](examples/check.py) checks the committed descriptor against protoc, compares both generation paths and round-trips 1,026 records with an independent Python peer. Only that peer knows the additional fields on nested stations and readings.
