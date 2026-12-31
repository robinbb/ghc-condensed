{-# LANGUAGE TemplateHaskell #-}
module T15783B(f) where

import Prelude

d = 0

f = [|| d ||]
