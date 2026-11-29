{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE ConstraintKinds #-}

module T8507 where

import Text.Read (Read)
import Text.Show (Show)

type Stringy1 a = (Read a, Show a)

$([d|type Stringy2 a = (Read a, Show a) |])
