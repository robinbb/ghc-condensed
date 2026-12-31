module Bug (tst) where
import Prelude
tst :: Float -> Bool
tst x = truncate x > (0::Int)
