module T21948 where

import Prelude (fromInteger)

import Data.Bool (otherwise)
import Control.Monad (Monad(return))
import Data.Ord (Ord((<=)))
import System.IO (IO)
import Prelude (Num((-)), seq)

import GHC.Int( Int64 )

nf' :: (b -> ()) -> (a -> b) -> a -> (Int64 -> IO ())
nf' reduce f x = go
  where
    go n | n <= 0    = return ()
         | otherwise = let !y = f x
                       in reduce y `seq` go (n-1)
