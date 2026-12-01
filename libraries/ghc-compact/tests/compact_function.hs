import Prelude (fromInteger)
import Data.Int (Int)
import Prelude (Num((+)))
import GHC.Compact

data HiddenFunction = HiddenFunction (Int -> Int)

main = compact (HiddenFunction (+1))
