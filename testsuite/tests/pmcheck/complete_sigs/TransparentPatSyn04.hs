{-# LANGUAGE PatternSynonyms, ViewPatterns #-}
-- A COMPLETE pragma whose members the checker sees through, and which
-- cover their type, is unnecessary: an error. Each of the four sets is
-- one: two transparent synonyms, the same with a type annotation, two
-- data constructors, and a synonym that views through a function, Shown,
-- whose pragma would tell the checker that every value of the type
-- carries a Show dictionary, which a match that needs it says by
-- scrutinising the view instead.
module TransparentPatSyn04 where

import Prelude (Bool(..), Show, error)

data Choice a = Choice Bool a

pattern LeftChoice, RightChoice :: a -> Choice a
pattern LeftChoice a = Choice False a
pattern RightChoice a = Choice True a
{-# COMPLETE LeftChoice, RightChoice #-}
{-# COMPLETE RightChoice, LeftChoice :: Choice #-}

data T = A | B
{-# COMPLETE A, B #-}

data ShowInst a where
  ShowInst :: Show a => ShowInst a

newtype Showable a = Showable a

showInst :: Showable a -> ShowInst a
showInst _ = error "showInst"

pattern Shown :: () => Show a => Showable a
pattern Shown <- (showInst -> ShowInst)
{-# COMPLETE Shown #-}
