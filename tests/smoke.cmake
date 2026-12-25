set(output "${CMAKE_CURRENT_BINARY_DIR}/${MODE}")
file(MAKE_DIRECTORY "${output}")
set(points "${output}/tetra.res_sample.pts")
file(REMOVE "${points}")
if(MODE STREQUAL "volume")
    set(options --volumetric)
endif()

execute_process(
    COMMAND "${CLI}" --in-mesh "${CMAKE_CURRENT_LIST_DIR}/tetra.mesh"
            ${options} -s 32 -p 4 -m 2 --out-pts "${output}"
    COMMAND_ERROR_IS_FATAL ANY
)
file(STRINGS "${points}" sites REGEX "^v ")
list(LENGTH sites count)
if(NOT count EQUAL 32)
    message(FATAL_ERROR "Expected 32 sites, got ${count}")
endif()
