import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import MissingH.List
main = do
   c <- getContents
   putStr (unlines(filter (\line -> contains "Haskell" line)
                          (lines c)))

