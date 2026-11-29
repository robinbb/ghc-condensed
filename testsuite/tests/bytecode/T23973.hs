{-# LANGUAGE GADTs #-}
{-# LANGUAGE LinearTypes #-}

module Main (main) where

import Data.Function (($))
import System.IO (IO, print)

data Ur a where
  Ur :: a -> Ur a

unur :: Ur a -> a
unur (Ur a) = a

segvGHCi :: Ur ()
segvGHCi = Ur $ ()

main :: IO ()
main = print (unur segvGHCi)

