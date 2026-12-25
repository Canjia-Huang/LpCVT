# LpCVT

基于 [Geolio](https://github.com/Canjia-Huang/geolio) 的曲面与体网格 LpCVT 命令行工具。算法由 Geolio 提供，本仓库维护命令行入口、构建配置和测试。原作者版本保存在 `original-author` 分支（`2965866`）。

## 构建

需要 CMake 3.30+、支持 C++20 的编译器，以及已配置好依赖的 Geolio 源码树。默认查找同级目录 `../geolio`。本项目只链接 `Geolio::geolio`，Geogram、Eigen、CLI11 等由 Geolio 的构建配置提供。请按 Geolio 的要求准备 Geogram 并设置 `GEOGRAM_DIR`。

```sh
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel
ctest --test-dir build --output-on-failure
./build/bin/LpCVT --help
```

若 Geolio 位于其他位置，在配置时加入 `-DGEOLIO_DIR=/path/to/geolio`。本项目使用 Geolio 的 `third_party` 和 `src/geolio` 构建库，跳过整个 `app` 目录。已在 macOS 上使用 Geolio 提交 `afb9a3f` 验证。

## 使用

在四面体表面优化 32 个采样点，保存点集、受限 Voronoi 图和受限 Delaunay 三角网格。

```sh
./build/bin/LpCVT --in-mesh tests/tetra.mesh -p 4 -s 32 -m 10 \
  --out-pts build/sites.pts --out-rvd build/rvd.geogram --out-rdt build/rdt.obj
```

在四面体内部优化采样点。体模式要求输入已有四面体单元。

```sh
./build/bin/LpCVT --in-mesh tests/tetra.mesh --volumetric \
  -s 32 -m 10 --out-pts build/volume.pts
```

- `-p` 指定 2 到 16 之间的偶数，默认 2。
- `-s` 指定初始采样数，默认 10000。传入 `--in-pts sites.pts` 可从已有点集继续优化，每行格式为 `v x y z`。
- `-m` 指定最大 Newton 迭代次数，默认 100。
- `-f` 接受正数，启用基于曲率方向的各向异性度量。
- `--predicates` 可选 `fast`（默认）或 `exact`。
- 仅写出显式指定的输出。传入已有目录时，文件名由输入网格名加上 `.res_sample.pts`、`.res_rvd.geogram` 或 `.res_rdt.obj` 生成。保存体网格的 RDT 时请显式指定支持体单元的文件名，例如 `build/volume.geogram`。
