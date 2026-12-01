{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Safe #-}
-- | Import (now safe by default) modules.
module Main where

import Prelude (fromInteger)

import Data.List ((++))
import Data.Function (($))
import Text.Show (Show(show))
import System.IO (IO, putStrLn)

import Control.Monad.ST ()
import Control.Monad.ST.Lazy ()
import Foreign.ForeignPtr ()
import Foreign

f :: Int
f = 2

main :: IO ()
main = putStrLn $ "X is: " ++ show f

