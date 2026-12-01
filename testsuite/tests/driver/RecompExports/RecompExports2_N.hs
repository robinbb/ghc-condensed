module RecompExports2_N where
import RecompExports2_M

import Prelude (fromInteger)

import Data.Int (Int)

bar :: Int
bar = 99

baz :: Int
baz = bar

-- an unused import is an error: an imported name is used once
_u = foo
