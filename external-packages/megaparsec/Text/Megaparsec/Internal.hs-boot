{-# LANGUAGE RoleAnnotations #-}

module Text.Megaparsec.Internal
  ( Reply,
  )
where

import Data.Kind (Type)

type role Reply nominal nominal representational

data Reply (e :: Type) (s :: Type) (a :: Type)
