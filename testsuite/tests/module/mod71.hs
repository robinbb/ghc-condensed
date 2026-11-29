{-# OPTIONS_GHC -fno-warn-typed-holes #-}
-- !!! Illegal _ in expression
module M where
import Prelude  -- prelude-imports: no dump; list the names by hand
f x = x _ 1
