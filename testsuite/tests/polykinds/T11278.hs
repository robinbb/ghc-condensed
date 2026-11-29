{-# LANGUAGE ConstraintKinds #-}

module A where

import Text.Read (Read)
import Text.Show (Show)

type K a = (Show a, Read a)
class K a => C a where
