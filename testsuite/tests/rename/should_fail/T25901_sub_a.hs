
module T25901_sub_a where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Proxy (Proxy (type ..))  -- should not bring the data constructor Proxy into scope

p :: Proxy String
p = Proxy  -- error: the data constructor is not in scope