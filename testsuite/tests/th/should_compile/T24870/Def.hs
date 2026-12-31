{-# LANGUAGE TemplateHaskell #-}

module SDef where

import Prelude

{-# NOINLINE aValue #-}
aValue = True

{-# NOINLINE aStrictFunction #-}
aStrictFunction !x = [| x |]
