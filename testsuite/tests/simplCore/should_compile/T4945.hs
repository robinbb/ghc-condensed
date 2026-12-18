module Main where

import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger)

import Data.Function (($))
import Control.Monad (Monad(return))
import Data.Ord (Ord((>)))
import Text.Read (read)
import System.IO (IO)
import Prelude (Num((+), (-)))

import Data.Int
import Data.Array.Base
import Control.Monad.ST
import System.Environment

main :: IO ()
main = do
  [_nr, _len] <- getArgs
  let nRounds = read _nr :: Int
      len = read _len :: Int
  stToIO $ do
    arr <- newArray (1, len) 0
   
    let spin :: STUArray s Int Int -> Int -> Int -> Int -> ST s ()
        spin _   _ i n | i > n = return ()
        spin a r i n = do x <- unsafeRead a i
                          unsafeWrite a i $ x + r
                          spin a r (i + 1) n
       
        loop :: STUArray s Int Int -> Int -> ST s ()
        loop _   r | r > nRounds = return ()
        loop a r = do
            k <- getNumElements a
            spin a r 0 (k - 1)
            loop a (r + 1)
   
    loop arr 1
