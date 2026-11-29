module Bug where

import Prelude  -- prelude-imports: no dump; list the names by hand

import T13915a_Foo

data Proxy (a :: k)
data S = MkS (Proxy 'MkT)
