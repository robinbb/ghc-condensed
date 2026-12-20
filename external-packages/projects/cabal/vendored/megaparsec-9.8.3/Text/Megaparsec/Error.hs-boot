{-# LANGUAGE RoleAnnotations #-}
{-# LANGUAGE Safe #-}

module Text.Megaparsec.Error
  ( ParseError,
  )
where

import Data.Kind (Type)

type role ParseError nominal nominal

data ParseError (s :: Type) (e :: Type)
