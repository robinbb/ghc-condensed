{-# LANGUAGE CPP, PackageImports #-}
{-# LANGUAGE Safe #-}
module Data.Type.Equality.Compat (
  -- * The equality types
  (:~:)(..),
  type (~~),
  (:~~:)(..),

  -- * Working with equality
  sym, trans, castWith, gcastWith,
  apply,
  inner,
  outer,

  -- * Inferring equality from other types
  TestEquality(..),

  -- * Boolean type-level equality
  type (==),
) where


import "base" Data.Type.Equality

