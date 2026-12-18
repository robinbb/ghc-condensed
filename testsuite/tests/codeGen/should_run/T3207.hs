module Main where

import Data.Eq ((==))
import Control.Monad ((>>=), (>>))
import Prelude (fromInteger)

import Data.List ((++))
import Data.Function (($))
import Text.Show (Show(show))
import System.IO (IO, print)
import Prelude (Num((+)), error)

import Control.Monad.ST.Lazy
import Data.STRef.Lazy
import Data.Array.ST
import Data.Int

data Refs s = Refs
    { memory    :: STArray s Int8 Int8
    , pc        :: STRef s Int8
    }

main :: IO ()
main = do
    print $ runST m
  where
    m = do
      m' <- newArray_ (0,30)
      p <- newSTRef 0
      let _r = Refs m' p  -- fixes the element types of m and p
      writeArray m' 0 0x4
      v <- readSTRef p
      modifySTRef p (+1)
--      trace ("v: " ++ show v) $ return ()
      op <- readArray m' v
      case {- trace ("v: " ++ show v) $ -} op of
          0x4 -> modifySTRef p (+100) -- should run this
          n   -> error ("should never match this: " ++ show n)
