module SpecHook where

import Prelude  -- prelude-imports: no dump; list the names by hand

import           Test.Hspec
import qualified MyFormatter

hook :: Spec -> Spec
hook = MyFormatter.use
