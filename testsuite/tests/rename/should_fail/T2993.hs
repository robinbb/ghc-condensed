{-# LANGUAGE TypeOperators #-}

-- #2993

module T2993 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Function ((.))
import Prelude ((<*>))  -- in scope on purpose: the suggestion below is about it

foo b a = a <**> b . b

