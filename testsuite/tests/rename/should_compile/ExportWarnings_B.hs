-- B is exported by ExportWarnings_base twice, once with a warning and
-- once without; a duplicate export is an error unless one of the items
-- is a module re-export, so the unwarned path is `module Unwarned`.
module ExportWarnings_B (B(..)) where

data B = B1 | B2
