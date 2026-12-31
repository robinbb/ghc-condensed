{-# OPTIONS_GHC -Wmissing-exported-signatures #-}

module Bug (Data.List.intercalate, x) where

import Prelude

import qualified Data.List

intercalate = True

x :: Bool
x = intercalate
