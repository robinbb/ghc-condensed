import Prelude (fromInteger)
import Data.Bool (otherwise)
import Control.Monad (Monad(return, (>>=)))
import Data.Ord (Ord((>)))
import Data.Int (Int)
import System.IO (IO, print)
import Prelude (undefined, userError)
import Control.Exception

-- This should result in the "What" exception, not the undefined.
{-# NOINLINE f #-}
f :: Int -> Int -> IO Int
f x y | x>0       = throwIO (userError "What")
      | y>0       = return 1
      | otherwise = return 2

main = f 2 undefined >>= print
