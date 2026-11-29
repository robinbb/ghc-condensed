{-# LANGUAGE TemplateHaskell #-}

module SDef where

import Data.Bool (Bool(True))

{-# NOINLINE aValue #-}
aValue = True

{-# NOINLINE aStrictFunction #-}
aStrictFunction !x = [| x |]
