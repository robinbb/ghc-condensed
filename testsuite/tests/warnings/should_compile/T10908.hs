{-# OPTIONS_GHC -fwarn-missing-exported-signatures #-}

module Bug (Data.List.intercalate, x) where

import Data.Bool (Bool(True))

import qualified Data.List

intercalate = True

x :: Bool
x = intercalate
