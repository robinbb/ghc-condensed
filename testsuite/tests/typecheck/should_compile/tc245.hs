-- Test for trac #2937

{-# LANGUAGE GADTs, TypeFamilies #-}

module Tc245 where

import Data.Int (Int)
import Data.String (String)

import Tc245_A

instance Foo Int where
    data Bar Int _ where
        Baz :: Bar Int String
