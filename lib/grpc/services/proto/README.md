# Standard gRPC descriptors

`standard.pb` is a binary Protobuf FileDescriptorSet compiled with libprotoc 37.0 from [grpc/grpc-proto at a0515b7](https://github.com/grpc/grpc-proto/tree/a0515b76877ff1298b0f430198043705a216541d). The source schemas are unchanged. The build uses the Rattle [Protobuf generator](../../../protobuf/codegen) to create the message and service declarations from this file.

The gRPC Authors hold copyright on [health.proto](https://github.com/grpc/grpc-proto/blob/a0515b76877ff1298b0f430198043705a216541d/grpc/health/v1/health.proto) (2015), [reflection v1](https://github.com/grpc/grpc-proto/blob/a0515b76877ff1298b0f430198043705a216541d/grpc/reflection/v1/reflection.proto) and [reflection v1alpha](https://github.com/grpc/grpc-proto/blob/a0515b76877ff1298b0f430198043705a216541d/grpc/reflection/v1alpha/reflection.proto) (2016). These schemas use the [Apache License 2.0](LICENSE).

## Caveats / Unsupported

- The fixture contains only `grpc.health.v1.Health` (Check, List and Watch) and `ServerReflection` (v1 and v1alpha). It contains no application schemas or source locations. Supply application descriptors separately with all imports included.
- Building these bindings registers no RPCs. The [service router](../README.md#health-and-discovery) enables health and reflection explicitly. Installing reflection loads all three standard descriptors, even when only the v1 reflection route is enabled. Use ListServices to see the advertised services.
- The pinned v1 and v1alpha request and response fields share a wire layout. The server reuses the v1 codec on both paths. Recheck that layout and rerun the [interoperability check](../README.md#verification) when updating either schema.
- Descriptor files with the same name must be byte-identical to share a registry. Different compiler versions or options can change the bytes. Use the pinned revision, compiler and file order for exact reproduction.

## Reproduction

To reproduce from the repository root with Bash, Git and protoc, run

```sh
work=$(mktemp -d)
revision=a0515b76877ff1298b0f430198043705a216541d
git clone https://github.com/grpc/grpc-proto.git "$work/grpc-proto"
git -C "$work/grpc-proto" checkout --detach "$revision"
protoc -I "$work/grpc-proto" --include_imports --descriptor_set_out="$work/standard.pb" \
    grpc/health/v1/health.proto \
    grpc/reflection/v1/reflection.proto \
    grpc/reflection/v1alpha/reflection.proto
cmp "$work/standard.pb" lib/grpc/services/proto/standard.pb
```

The SHA-256 digest is `e0bb9d1b0290b25183606d9c273f136dae0aaa00c7adb28573300282bf85fc83`.

The separate interoperability fixture has its own [source schema](../interop/exchange.proto). Regenerate that file from `lib/grpc/services/interop` with `protoc --include_imports --descriptor_set_out=exchange.pb exchange.proto`. The Python cross-check compares both representations before opening a connection.
