
{-# LANGUAGE GeneralizedNewtypeDeriving #-}

module T1133 where

import Data.Enum (Enum)
import Data.Int (Int)

import T1133a ()
newtype X = X Int deriving Enum
