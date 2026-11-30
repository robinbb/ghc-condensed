-- B.hs
{-# LANGUAGE TemplateHaskell #-}
module B where
import Prelude (fromInteger)
import A
x = $(a)
