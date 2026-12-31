{-# LANGUAGE TemplateHaskell #-}
module T22807B where
import Prelude
import T22807A

$(pure xs)
