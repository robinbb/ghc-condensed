
module M where
import Prelude
import Data.Char
{-# INLINE f #-}
f = map ord . map chr
