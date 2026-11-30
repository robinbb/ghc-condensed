{-# LANGUAGE MagicHash, TypeFamilies, TypeApplications #-}

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import Data.Int (Int)
import System.IO (print)
import HasFieldFail01_A (T(MkT))

import GHC.Records (HasField(..))

-- This should fail to solve the HasField constraint, because foo is
-- not in scope.
main = print (getField @"foo" (MkT 42) :: Int)
