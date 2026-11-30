{-# LANGUAGE Trustworthy #-}

module GHC.IO.Encoding.CodePage.Table
    ( module GHC.Internal.IO.Encoding.CodePage.Table
    ) where

import GHC.Internal.Classes ((==))
import GHC.Internal.Control.Monad ((>>=), (>>))
import GHC.Internal.Control.Monad.Fail (fail)
import GHC.Internal.Num (fromInteger, negate)
import GHC.Internal.Real (fromRational)

import GHC.Internal.IO.Encoding.CodePage.Table

