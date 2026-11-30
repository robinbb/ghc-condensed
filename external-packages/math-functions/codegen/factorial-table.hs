-- Generate table for double factorials

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import Data.Function (($))
import System.IO (IO)
factorials :: [Integer]
factorials = scanl (*) 1 [1..]

factorialsDouble :: [Double]
factorialsDouble
  = takeWhile (not . isInfinite)
  $ fmap fromInteger factorials

main :: IO ()
main = do
  putStrLn "  [ 1.0"
  mapM_ (\x -> putStrLn $ "  , " ++ show x) $ tail factorialsDouble
  putStrLn "  ]"
