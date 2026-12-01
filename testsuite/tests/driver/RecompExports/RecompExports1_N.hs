module RecompExports1_N where
import RecompExports1_M(foo, T(Foo), S(..))

import Prelude (fromInteger)

import Data.Int (Int)

quux :: Int
quux = 7

-- an unused import is an error: the imported names are used once
_u = (foo, Foo, S1)
