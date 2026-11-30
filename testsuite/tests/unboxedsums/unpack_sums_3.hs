-- Check that we can unpack a strict Maybe Int field.
import Control.Monad ((>>))
import Prelude (fromInteger)
import Data.List (map)
import Data.Maybe (Maybe(Just, Nothing))
import Control.Monad (Monad(return))
import Data.Eq (Eq((==)))
import Data.Int (Int)
import System.IO (putStrLn)
import System.Exit

data T = MkT {-# UNPACK #-} !(Maybe Int)

xs = Nothing : [Just n | n <- [1..10]]

ts = map MkT xs

main = if xs == map (\(MkT m) -> m) ts
  then return ()
  else do
    putStrLn "Error in packing and unpacking!"
    exitFailure
