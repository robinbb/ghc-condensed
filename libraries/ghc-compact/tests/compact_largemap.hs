import Control.Monad ((>>=), (>>))
import Prelude (fromInteger)
import Data.List (length)
import Text.Show (Show(show))
import System.IO (print)
import Prelude (Integer)
import GHC.Compact
import qualified Data.Map as Map

main = do
  let m = Map.fromList [(x,show x) | x <- [1..(10000::Integer)]]
  c <- compactWithSharing m
  print (length (show (getCompact c)))
  c' <- compact m
  print (length (show (getCompact c')))
