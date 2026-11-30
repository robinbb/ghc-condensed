{-# LANGUAGE TemplateHaskell #-}
module T3899 where

import Prelude (fromInteger)

import T3899a

f = $(nestedTuple 3)
