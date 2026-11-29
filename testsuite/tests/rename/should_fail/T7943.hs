module T7943 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Foo = A { bar :: String }
         | B String { bar :: String }
