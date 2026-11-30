import Control.Monad ((>>))
import Prelude (fromInteger)
import Data.Tuple (fst)
import Data.Char (Char)
import Data.Function (id)
import Data.Int (Int)
import System.IO (IO)
import ClosureSizeUtils

pap :: Int -> Char -> Int
pap x _ = x
{-# NOINLINE pap #-}

main :: IO ()
main = do
  assertSize (id :: Int -> Int) 1
  assertSize (fst :: (Int,Int) -> Int) 1
  assertSize (pap 1) 2

