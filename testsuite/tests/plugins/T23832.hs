{-# OPTIONS_GHC -fplugin DefaultMultiParam #-}
module Main where

import Prelude (fromInteger)

import Data.Function (($))
import Control.Applicative (Applicative(pure))
import Data.Int (Int)
import System.IO (IO)
import Prelude (Double)

class C a b where
    op :: a -> b -> ()

instance C Double Int where
    op _ _ = ()

main :: IO ()
main = pure $ op 1 2
