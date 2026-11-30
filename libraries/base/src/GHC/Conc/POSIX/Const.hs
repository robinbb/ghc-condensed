module GHC.Conc.POSIX.Const
    ( io_MANAGER_WAKEUP, io_MANAGER_DIE
    ) where

import GHC.Internal.Classes ((==))
import GHC.Internal.Control.Monad ((>>=), (>>))
import GHC.Internal.Control.Monad.Fail (fail)
import GHC.Internal.Num (fromInteger, negate)
import GHC.Internal.Real (fromRational)

import GHC.Internal.Conc.POSIX.Const
