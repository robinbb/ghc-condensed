{-# LANGUAGE TemplateHaskell #-}

module T7445 where
import Prelude
import T7445a

moo = $(foo)
