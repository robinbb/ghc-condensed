{-# LANGUAGE NoFieldSelectors #-}

module NFSExport (T(foo), def) where

import Data.Bool (Bool(False))

data T = MkT { foo :: Bool }

def :: T
def = MkT False
