# LpCVT

[![Build and test](https://github.com/Canjia-Huang/LpCVT/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/Canjia-Huang/LpCVT/actions/workflows/ci.yml)

LpCVT is a command-line tool for computing Lp centroidal Voronoi tessellations on surfaces and in volumes. [Geolio](https://github.com/Canjia-Huang/geolio) provides the algorithms. This repository contains the CLI, build configuration, and tests.

The `original-author` branch preserves the original implementation at commit `2965866`.

| Input mesh | Initial sample points |
| :---: | :---: |
| ![Input mesh](.assets/input_mesh.png) | ![Initial sample points](.assets/input_points.png) |
| **Resulting mesh** | **Optimized sample points** |
| ![Resulting mesh](.assets/res_mesh.png) | ![Optimized sample points](.assets/res_points.png) |
| **Restricted Voronoi diagram (RVD)** | **Centroidal Voronoi diagram (CVD)** |
| ![Restricted Voronoi diagram](.assets/res_RVD.png) | ![Centroidal Voronoi diagram](.assets/res_CVD.png) |

## Build and Test

You need CMake 3.30 or later, a C++20 compiler, and a Geolio source checkout with its dependencies configured. Follow Geolio's instructions to build Geogram and set `GEOGRAM_DIR` to the Geogram source directory.

CMake looks for Geolio in `../geolio` by default. To use another location, add `-DGEOLIO_DIR=/path/to/geolio` to the first command.

```sh
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel
ctest --test-dir build --output-on-failure
./build/bin/LpCVT --help
```

The CLI links only to `Geolio::geolio`. Geolio's build configuration supplies Geogram, Eigen, CLI11, and other transitive dependencies. CMake builds the library from Geolio's `third_party` and `src/geolio` directories and skips `app`.

## Usage

### Surface optimization

Optimize 2,000 sites on the three-hole model and save the sites, restricted Voronoi diagram (RVD), and restricted Delaunay triangulation (RDT).

```sh
./build/bin/LpCVT --in-mesh data/three_holes.obj -p 4 -s 2000 -m 10 \
  --out-pts build/sites.pts --out-rvd build/rvd.geogram --out-rdt build/rdt.obj
```

### Volume optimization

Optimize 2,000 sites inside the same model. Volumetric mode requires tetrahedral cells. The included `data/three_holes.meshb` was generated from `data/three_holes.obj` with Geogram’s `vorpalite` using `tet=true tet:refine=false`.

```sh
./build/bin/LpCVT --in-mesh data/three_holes.meshb --volumetric \
  -s 2000 -m 10 --out-pts build/volume.pts
```

### Options

| Option | Description | Default |
| --- | --- | --- |
| `-p` | Lp exponent. Choose an even integer from 2 through 16. | `2` |
| `-s` | Number of initial sites to sample. | `10000` |
| `--in-pts` | Start from an existing point set and skip sampling. Each line must have the form `v x y z`. | Sample from the mesh |
| `-m` | Maximum number of Newton iterations. | `100` |
| `-f` | Supply a positive value to enable an anisotropic metric aligned with principal curvature directions. | Disabled |
| `--predicates` | Geometric predicate mode, either `fast` or `exact`. | `fast` |

### Output files

LpCVT writes only the outputs you request. Each output option accepts a file path or an existing directory. For a directory, LpCVT uses the input mesh name without its extension and appends the corresponding suffix.

| Option | Output | Filename suffix |
| --- | --- | --- |
| `--out-pts` | Optimized sites | `.res_sample.pts` |
| `--out-rvd` | Restricted Voronoi diagram | `.res_rvd.geogram` |
| `--out-rdt` | Restricted Delaunay triangulation | `.res_rdt.obj` |

For a volumetric RDT, specify a file format that supports volume cells, such as `--out-rdt build/volume.geogram`.
