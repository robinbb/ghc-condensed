module Data.String.Interpolate.Types
  ( InterpSegment(..)
  , Line, Lines
  )
where

import Prelude  -- prelude-imports: no dump; list the names by hand

data InterpSegment
  = Expression String
  | Verbatim String
  | Spaces Int
  | Tabs Int
  deriving (Eq, Show)

type Line = [InterpSegment]
type Lines = [Line]
