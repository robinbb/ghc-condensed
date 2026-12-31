{-# OPTIONS_GHC -XStandaloneDeriving #-}

-- Test #2394

module Foo where

import Prelude

import Data.Data(Data)

deriving instance (Data a,Data b) => Data (a->b)
