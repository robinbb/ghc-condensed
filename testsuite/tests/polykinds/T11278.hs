{-# LANGUAGE ConstraintKinds #-}

module A where

import Prelude

type K a = (Show a, Read a)
class K a => C a where
