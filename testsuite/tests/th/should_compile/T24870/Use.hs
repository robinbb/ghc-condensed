{-# LANGUAGE TemplateHaskell #-}

module SUse where

import SDef
import GHC.Exts

bar = $( inline aStrictFunction aValue )
