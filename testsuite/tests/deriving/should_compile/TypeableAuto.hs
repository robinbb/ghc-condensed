{-# LANGUAGE StandaloneDeriving #-}

module TypeableAuto where

import Data.Typeable


data A = A

data B = B

data C = C

test = [ typeRep [A], typeRep [B], typeRep [C]
       , typeRep (Proxy :: Proxy 'B), typeRep (Proxy :: Proxy 'C)]
