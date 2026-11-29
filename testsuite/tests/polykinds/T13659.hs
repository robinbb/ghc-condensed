{-# LANGUAGE GADTs, EmptyDataDecls, TypeFamilies, TypeOperators #-}

{- Defines a C-like printf function using promoted data types. -}

module T13659 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

-- format string parameterized by a list of types
data Format (fmt :: [Type]) where
  X :: Format '[]                   -- empty string, i.e. ""
  L :: a -> String -> Format '[]    -- string literal, e.g. "hello"
  S :: a -> Format '[String]        -- "%s"
  I :: Format a -> Format '[Int, a] -- "%d"
