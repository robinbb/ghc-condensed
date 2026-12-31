{-# LANGUAGE DeriveAnyClass #-}

module T9968 where

import Prelude

class C a b
data X = X deriving (C Int)

