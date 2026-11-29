-- !!! Re-exporting qualified import.
module M (module Data.List) where 

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.List as Data.Char


