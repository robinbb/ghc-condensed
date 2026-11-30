{-# LANGUAGE TemplateHaskell #-}
module T15783B(f) where

import Prelude (fromInteger)

d = 0

f = [|| d ||]
