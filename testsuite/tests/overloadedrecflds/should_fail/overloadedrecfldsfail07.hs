-- Test type errors contain field names, not selector names


import Prelude
data T = MkT { x :: Int }

y = x x

main = return ()
