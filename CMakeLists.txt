cmake_minimum_required(VERSION 3.19)

project(TagCraft LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_AUTORCC ON)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

find_package(Qt6 6.5 REQUIRED COMPONENTS Core Gui Sql Widgets Concurrent)

# Gestione TagLib (su Arch Linux la configurazione CMake/PkgConfig è nativa)
find_package(TagLib NO_MODULE QUIET)

if(NOT TagLib_FOUND)
    # Fallback su PkgConfig per distribuzioni come Ubuntu/Debian
    find_package(PkgConfig REQUIRED)
    pkg_check_modules(TagLib REQUIRED IMPORTED_TARGET taglib)
    
    # Crea il target ALIAS TagLib::TagLib se non esiste già
    if(NOT TARGET TagLib::TagLib)
        add_library(TagLib::TagLib ALIAS PkgConfig::TagLib)
    endif()
endif()

qt_standard_project_setup()

set(CMAKE_AUTOUIC_SEARCH_PATHS
    ${CMAKE_CURRENT_SOURCE_DIR}/src/ui
)

qt_add_executable(TagCraft
    WIN32
    MACOSX_BUNDLE

    resources.qrc

    src/main.cpp

    src/model/artist.h
    src/model/artist.cpp
    src/model/album.h
    src/model/album.cpp
    src/model/genre.h
    src/model/genre.cpp
    src/model/track.h
    src/model/track.cpp

    src/dao/trackdao.h
    src/dao/trackdao.cpp
    src/dao/albumdao.h
    src/dao/albumdao.cpp
    src/dao/artistdao.h
    src/dao/artistdao.cpp
    src/dao/genredao.h
    src/dao/genredao.cpp

    src/ui/mainwindow.cpp
    src/ui/mainwindow.h
    src/ui/widgets/navigationsidebar.h
    src/ui/widgets/navigationsidebar.cpp
    src/ui/widgets/detailspanel.h
    src/ui/widgets/detailspanel.cpp
    src/ui/widgets/itemtableview.h
    src/ui/widgets/itemtableview.cpp
    src/ui/tablemodels/abstractlibrarytablemodel.h
    src/ui/tablemodels/tracktablemodel.h
    src/ui/tablemodels/tracktablemodel.cpp
    src/ui/tablemodels/albumtablemodel.h
    src/ui/tablemodels/albumtablemodel.cpp
    src/ui/tablemodels/artisttablemodel.h
    src/ui/tablemodels/artisttablemodel.cpp
    src/ui/tablemodels/genretablemodel.h
    src/ui/tablemodels/genretablemodel.cpp
    src/ui/editmodels/abstracteditmodel.h
    src/ui/editmodels/trackeditmodel.h
    src/ui/editmodels/trackeditmodel.cpp
    src/ui/editmodels/batchtrackeditmodel.h
    src/ui/editmodels/batchtrackeditmodel.cpp
    src/ui/editmodels/albumeditmodel.h
    src/ui/editmodels/albumeditmodel.cpp
    src/ui/editmodels/artisteditmodel.h
    src/ui/editmodels/artisteditmodel.cpp
    src/ui/editmodels/genreeditmodel.h
    src/ui/editmodels/genreeditmodel.cpp
    src/ui/dialogs/editmetadatadialog.h
    src/ui/dialogs/editmetadatadialog.cpp
    
    src/db/databasemanager.h
    src/db/databasemanager.cpp
    src/db/sqlparser.cpp
    src/db/sqlparser.h
    src/db/entitymapper.cpp
    src/db/entitymapper.h
    src/db/sqlexecutor.h
    src/db/sqlexecutor.cpp
    src/db/transactionmanager.h
    src/db/transactionmanager.cpp
    
    src/utils/dbutils.h
    src/utils/tagmapper.h
    src/utils/tagmapper.cpp
    src/utils/imageutils.h
    src/utils/imageutils.cpp
    src/utils/formatter.h
    src/utils/formatter.cpp
    src/utils/logger.h
    src/utils/logger.cpp

    src/storage/storagemanager.h
    src/storage/storagemanager.cpp
    src/storage/libraryscanner.h
    src/storage/libraryscanner.cpp
        
    src/dto/trackdto.h
    src/dto/trackfilesystemdto.h
    src/dto/scanresultdto.h
    src/dto/searchresultdto.h
    src/dto/navigationsection.h
    src/dto/viewmode.h
    src/dto/editfield.h
    src/dto/constants.h
    src/dto/firsttrackcovers.h
    src/dto/albumdto.h
    src/dto/undoaction.h

    src/controller/appcontroller.h
    src/controller/appcontroller.cpp
    src/controller/databasecontroller.h
    src/controller/databasecontroller.cpp
    src/controller/storagecontroller.h
    src/controller/storagecontroller.cpp
    src/controller/metadatacontroller.h
    src/controller/metadatacontroller.cpp
    src/controller/librarycontroller.h
    src/controller/librarycontroller.cpp

)

target_include_directories(TagCraft
    PRIVATE
        ${CMAKE_CURRENT_SOURCE_DIR}/src
        ${TagLib_INCLUDE_DIRS}
)

# Link delle librerie Qt e TagLib
target_link_libraries(TagCraft
    PRIVATE
        Qt6::Core
        Qt6::Concurrent
        Qt6::Gui
        Qt6::Sql
        Qt6::Widgets
        TagLib::TagLib
)

include(GNUInstallDirs)

install(TARGETS TagCraft
    BUNDLE  DESTINATION .
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
)

if(UNIX AND NOT APPLE)
    # Voce nel menu di KDE / KRunner e icona
    configure_file(packaging/tagcraft.desktop.in tagcraft.desktop @ONLY)
    install(FILES ${CMAKE_CURRENT_BINARY_DIR}/tagcraft.desktop
        DESTINATION ${CMAKE_INSTALL_DATADIR}/applications)
    install(FILES packaging/tagcraft.png
        DESTINATION ${CMAKE_INSTALL_DATADIR}/icons/hicolor/256x256/apps)
else()
    # Il deploy delle librerie Qt serve solo su Windows/macOS
    qt_generate_deploy_app_script(
        TARGET TagCraft
        OUTPUT_SCRIPT deploy_script
        NO_UNSUPPORTED_PLATFORM_ERROR
    )
    install(SCRIPT ${deploy_script})
endif()