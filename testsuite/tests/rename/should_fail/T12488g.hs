{-# LANGUAGE TypeFamilies #-}
module T12488g
  ( C (data (+++),
       type (++-))
  ) where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C a where
  type (+++) a
  (++-) :: a -> a
