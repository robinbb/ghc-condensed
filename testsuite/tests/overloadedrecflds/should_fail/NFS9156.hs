{-# LANGUAGE NoFieldSelectors #-}
module NFS9156 where
import Prelude  -- prelude-imports: no dump; list the names by hand
data D = D1 { f1 :: Int }
       | D2 { f1, f1 :: Int }
