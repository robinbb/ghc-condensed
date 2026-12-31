{-# LANGUAGE TemplateHaskell #-}
module T15815A where

import Prelude

mkFoo tyQ = [d|
    foo :: a ~ $(tyQ) => a
    foo = undefined
  |]
