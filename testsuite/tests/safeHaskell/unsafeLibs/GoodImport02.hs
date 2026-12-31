{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Safe #-}
-- | Import (now safe by default) modules.
module Main where

import Prelude

import Control.Monad.ST ()
import Control.Monad.ST.Lazy ()
import Foreign.ForeignPtr ()

f :: Int
f = 2

main :: IO ()
main = putStrLn $ "X is: " ++ show f

