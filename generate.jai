AT_COMPILE_TIME :: true;

#if AT_COMPILE_TIME {
    #run,stallable {
        set_build_options_dc(.{do_output=false});
        options := get_build_options();
        args := options.compile_time_command_line;
        if !generate_bindings(args, options.minimum_os_version) {
            compiler_set_workspace_status(.FAILED);
        }
    }
} else {
    #import "System";

    main :: () {
        set_working_directory(path_strip_filename(get_path_of_running_executable()));
        if !generate_bindings(get_command_line_arguments(), #run get_build_options().minimum_os_version) {
            exit(1);
        }
    }
}

generate_bindings :: (args: [] string, minimum_os_version: type_of(Build_Options.minimum_os_version)) -> bool {
    #if OS == {
        case .WINDOWS;
            lib_directory   := "bin/windows";
            lib_base_name   := "box3d";
            lib_identifier  := "box3d";
            output_filename := "windows.jai";
        case .MACOS;
            assert(false, "Only Windows is supported for now.");
            output_filename := "macos.jai";
        case .LINUX;
            assert(false, "Only Windows is supported for now.");
            output_filename := "linux.jai";
        case;
            assert(false);
    }

    using options: Generate_Bindings_Options;

    os  = OS;
    cpu = CPU;

    array_add(*library_search_paths, lib_directory);
    array_add(*libraries, .{filename=lib_base_name,identifier=lib_identifier});

    box3d_files :: string.[
        "include/box3d/base.h",
        "include/box3d/box3d.h",
        "include/box3d/collision.h",
        "include/box3d/config.h",
        "include/box3d/constants.h",
        "include/box3d/id.h",
        "include/box3d/math_functions.h",
        "include/box3d/types.h",
    ];

    array_add(*include_paths, "include");
    array_add(*source_files, ..box3d_files);

    // #if OS == .MACOS {
    //     // For some reason macOS needs this, but Windows does not..
    //     array_add(*path_fragments_to_treat_as_non_system_paths, ..box3d_files);
    // }
    
    // #if OS == .LINUX {
    //     // For some reason Linux needs this, but Windows does not..
    //     array_add(*path_fragments_to_treat_as_non_system_paths, ..box3d_files);
    // }

    generate_library_declarations = false;
    footer = tprint("%1 :: #library \"%2/%3\";", lib_identifier, lib_directory, lib_base_name);

    auto_detect_enum_prefixes = true;
    log_stripped_declarations = false;
    generate_compile_time_struct_checks = false;

    return generate_bindings(options, output_filename);
}

#import "Basic";
#import "Bindings_Generator";
#import "BuildCpp";
#import "Compiler";
#import "File";
