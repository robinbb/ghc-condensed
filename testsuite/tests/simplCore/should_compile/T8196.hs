{-# OPTIONS_GHC -dcore-lint -O #-}
module T8196 where

import Data.Maybe (Maybe(Just))
import Data.Bool (Bool(True))
import Text.Show (Show)
import System.IO (print)

data T a b = MkT (a b)
   deriving Show

foo = print (MkT (Just True))
