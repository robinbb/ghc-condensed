module GHC.JS.Prim.Internal
    ( blockedIndefinitelyOnMVar
    , blockedIndefinitelyOnSTM
    , wouldBlock
    , ignoreException
    , setCurrentThreadResultException
    , setCurrentThreadResultValue
    ) where

import GHC.Internal.Classes ((==))
import GHC.Internal.Control.Monad ((>>=), (>>))
import GHC.Internal.Control.Monad.Fail (fail)
import GHC.Internal.Num (fromInteger, negate)
import GHC.Internal.Real (fromRational)

import GHC.Internal.JS.Prim.Internal
