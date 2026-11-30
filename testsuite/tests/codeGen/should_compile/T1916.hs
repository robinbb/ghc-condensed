module Bug (tst) where
import Prelude (fromInteger)
import Data.Bool (Bool)
import Data.Ord (Ord((>)))
import Data.Int (Int)
import Prelude (Float, RealFrac(truncate))
tst :: Float -> Bool
tst x = truncate x > (0::Int)
