-- Test type errors contain field names, not selector names


import Control.Monad (Monad(return))
import Data.Int (Int)
data T = MkT { x :: Int }

y = x x

main = return ()
