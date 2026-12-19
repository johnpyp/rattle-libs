This software is based in part on the work of the Independent JPEG Group.

The marker parser, scan and entropy code, sampling, integer transform weights and standard tables adapt Bun (`oven-sh/bun`, revision `a3362f02d662fde79adbfcbea00ad2d55380e0fb`, `src/jpeg` and `src/jsc/bindings/highway_jpeg.cpp`, MIT). Bun derives this codec from libjpeg-turbo 3.2.0. See [libjpeg-turbo licensing](LICENSE.md) and the [IJG notice](README.ijg).

This version adapts the codec for Rattle, checks application limits, keeps metadata handling in the media layer, and implements its pixel and transform operations directly in Rattle. The program does not link Bun, Highway or libjpeg.
