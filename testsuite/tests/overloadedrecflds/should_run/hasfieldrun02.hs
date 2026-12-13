{-# LANGUAGE OverloadedLabels,
             ExistentialQuantification,
             TypeApplications #-} module Main where

import Control.Monad ((>>))
import Prelude (fromInteger)
import Data.Bool (Bool(False, True))
import Data.Int (Int)
import System.IO (print)
import GHC.OverloadedLabels
import GHC.Records

data S = MkS { foo :: Int }
data T x y z = forall b . MkT { foo :: y, bar :: b }

instance HasField x r a => IsLabel x (r -> a) where
  fromLabel = getField @x

main = do print (#foo (MkS 42))
          print (#foo (MkT True False))
