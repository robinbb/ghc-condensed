module Settings.Builders.GhcPkg (ghcPkgBuilderArgs) where

import Settings.Builders.Common

ghcPkgBuilderArgs :: Args
ghcPkgBuilderArgs = mconcat
    [ builder (GhcPkg Recache) ? do
        pkgDbs    <- getPackageDbs
        -- Confusingly calls recache rather than init because shake "creates"
        -- the package db by virtue of creating the path to it, so we just recache
        -- to create the package.cache file.
        mconcat [ use_dbs pkgDbs, arg "recache" ]

    , builder (GhcPkg Copy) ? do
        verbosity <- expr getVerbosity
        pkgDbs    <- getPackageDbs
        mconcat [ use_dbs pkgDbs
                , arg "register"
                , verbosity < Verbose ? arg "-v0"
                ]
    , builder (GhcPkg Unregister) ? do
        verbosity <- expr getVerbosity
        pkgDbs    <- getPackageDbs
        mconcat [ use_dbs pkgDbs
                , arg "unregister"
                , arg "--force"
                , verbosity < Verbose ? arg "-v0"
                ]
    , builder (GhcPkg Update) ? do
        verbosity <- expr getVerbosity
        pkgDbs    <- getPackageDbs
        mconcat [ notM stage0 ? use_dbs pkgDbs
                , arg "update"
                , arg "--force"
                , verbosity < Verbose ? arg "-v0"
                , bootPackageDatabaseArgs
                , arg =<< getInput ] ]
    where
        getPackageDbs = do
            pkg <- getPackage
            loc <- getPackageDbLoc
            expr $ packageDbsFor pkg loc
        -- A cabal-install package's own database goes on top of the
        -- stage's, which the commands below then act on.
        -- See Note [The cabal-install package database] in "Context".
        use_dbs dbs = case dbs of
            db : private -> mconcat
                [ use_db db
                , mconcat [ arg ("--package-db=" ++ d) | d <- private ] ]
            [] -> error "ghcPkgBuilderArgs: no package database"
        use_db db = mconcat
            -- We use ghc-pkg's --global-package-db to manipulate our databases.
            -- We can't use --package-db (at least with stage0's ghc-pkg)
            -- because units in stage0's global package db would be in scope and
            -- ghc-pkg would disallow us the register a second "rts" unit in our
            -- database.
            --
            -- However ghc-pkg uses the path to the global package db to find
            -- the compiler "settings" file... So when it finds our newly
            -- generated settings file in _build/stageN, it may crash if it
            -- isn't the format it expects (#17601).
            --
            -- By chance, ghc-pkg only needs the "settings" file to query the
            -- arch/os to generate the path to the user package db, which we
            -- don't need.  So we disable it below to avoid failures.
            [ arg "--no-user-package-db"
            , arg "--global-package-db"
            , arg db
            ]

