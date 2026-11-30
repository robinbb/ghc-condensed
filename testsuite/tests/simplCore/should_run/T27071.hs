{-# LANGUAGE AllowAmbiguousTypes #-}
{-# LANGUAGE TypeApplications #-}
{-# OPTIONS_GHC -O -fworker-wrapper-cbv #-}
module Main where

import Prelude (fromInteger)

import Data.Bool (Bool)
import Data.Int (Int)
import Data.String (String)
import Text.Show (Show(show))
import System.IO (IO, putStrLn)

class MyClass a where
  myVal :: Int

instance MyClass Bool where
  myVal = 0

showMyVal :: forall a. MyClass a => String
showMyVal = show (myVal @a)
{-# NOINLINE showMyVal #-}

main :: IO ()
main = putStrLn (showMyVal @Bool)
