import Prelude (fromInteger)
import Data.List (map, sum)
import Data.Bool (otherwise)
import Data.Function (($))
import Data.Int (Int)
import System.IO (IO, print)
import Prelude (even)
import Data.Maybe

main :: IO ()
main = print $ even $ sum $ catMaybes $ map xx ([1..100000000] :: [Int])
  where
    xx n | even n    = Just n
         | otherwise = Nothing
