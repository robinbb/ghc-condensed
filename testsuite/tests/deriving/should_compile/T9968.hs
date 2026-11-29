{-# LANGUAGE DeriveAnyClass #-}

module T9968 where

import Data.Int (Int)

class C a b
data X = X deriving (C Int)

