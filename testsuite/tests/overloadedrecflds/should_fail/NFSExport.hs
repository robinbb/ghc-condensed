{-# LANGUAGE NoFieldSelectors #-}
module NFSExport (T(foo), foo) where -- only T(foo) is supported
import Prelude  -- prelude-imports: no dump; list the names by hand
data T = MkT { foo :: T }
