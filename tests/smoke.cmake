set(output "${CMAKE_CURRENT_BINARY_DIR}/${MODE}")
file(MAKE_DIRECTORY "${output}")
set(points "${output}/three_holes.res_sample.pts")
file(REMOVE "${points}")
if(MODE STREQUAL "volume")
    set(mesh three_holes.meshb)
    set(options --volumetric)
else()
    set(mesh three_holes.obj)
endif()

execute_process(
    COMMAND "${CLI}" --in-mesh "${CMAKE_CURRENT_LIST_DIR}/../data/${mesh}"
            ${options} -s 256 -p 4 -m 2 --out-pts "${output}"
    COMMAND_ERROR_IS_FATAL ANY
)
file(STRINGS "${points}" sites REGEX "^v ")
list(LENGTH sites count)
if(NOT count EQUAL 256)
    message(FATAL_ERROR "Expected 256 sites, got ${count}")
endif()
