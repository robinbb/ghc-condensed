-- B.hs
{-# LANGUAGE TemplateHaskell #-}
module B where
import Prelude
import A
x = $(a)
