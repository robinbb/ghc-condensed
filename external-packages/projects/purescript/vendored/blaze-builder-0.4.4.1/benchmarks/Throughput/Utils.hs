module Throughput.Utils (
  Endian(..)
) where


import Prelude  -- prelude-imports: no dump; list the names by hand

data Endian
    = Big
    | Little
    | Host
    deriving (Eq,Ord,Show)

