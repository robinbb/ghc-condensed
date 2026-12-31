{-# LANGUAGE NoFieldSelectors #-}

module NFSExport (T(foo), def) where

import Prelude

data T = MkT { foo :: Bool }

def :: T
def = MkT False
