
module T25901_sub_a where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Proxy (Proxy (type ..))  -- an error: a type wildcard on a data type brings nothing along

p :: Proxy String
p = Proxy  -- not reached: the import above is rejected