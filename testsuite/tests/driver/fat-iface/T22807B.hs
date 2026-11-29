{-# LANGUAGE TemplateHaskell #-}
module T22807B where
import Control.Applicative (Applicative(pure))
import T22807A

$(pure xs)
