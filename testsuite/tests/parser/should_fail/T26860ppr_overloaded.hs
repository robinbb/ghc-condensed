{-# LANGUAGE OverloadedStrings #-}

module T26860ppr_overloaded where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Data.String (fromString)
import Prelude (fromInteger, fromRational, negate)

import Data.Int (Int)

-- Test that the error message containing the string literal is well-formatted.
-- See also: parser/should_fail/MultilineStringsError
x :: Int
x = "first line \
    \asdf\n\
    \second line"

