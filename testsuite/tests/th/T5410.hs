{-# LANGUAGE TemplateHaskell #-}
module Main where

import Data.Function (id)
import Text.Show (Show(showsPrec), showString)
import System.IO (print)

$([d| instance Show (a -> b) where
         showsPrec _ _ = showString "<function>"
  |])

main = print id
