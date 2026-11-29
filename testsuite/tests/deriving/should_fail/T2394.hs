{-# OPTIONS_GHC -XStandaloneDeriving #-}

-- Test #2394

module Foo where

import Text.Show (Show)

import Data.Data(Data)

deriving instance (Data a,Data b) => Data (a->b)
