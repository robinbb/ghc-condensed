{-# LANGUAGE TemplateHaskell #-}
-- Should not report shadowing (GHC 7.4 did)

module T7092 where

import Prelude (fromInteger)

import T7092a

blah = $(code)
