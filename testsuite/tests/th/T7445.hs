{-# LANGUAGE TemplateHaskell #-}

module T7445 where
import Prelude (fromInteger)
import T7445a

moo = $(foo)
