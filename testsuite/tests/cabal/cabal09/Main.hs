{-# LANGUAGE PackageImports #-}
import Prelude  -- prelude-imports: no dump; list the names by hand
-- the module the reexport package re-exports from base
import "reexport" Data.List.NonEmpty ()
main = return ()
