{-# LANGUAGE TemplateHaskell #-}
module T15815A where

import Prelude (undefined, type (~))

mkFoo tyQ = [d|
    foo :: a ~ $(tyQ) => a
    foo = undefined
  |]
