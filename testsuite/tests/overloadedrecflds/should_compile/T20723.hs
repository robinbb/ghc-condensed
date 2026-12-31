{-# LANGUAGE OverloadedRecordDot #-}
module T20723 where

import GHC.Records (getField)

import Prelude

data Rec = Rec { as :: Int, dependency :: Int, signature :: Int, javascript :: Int }

res r = r.as + r.dependency + r.signature + r.javascript



