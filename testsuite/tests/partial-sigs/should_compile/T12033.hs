{-# LANGUAGE TypeFamilies, PartialTypeSignatures #-}

-- In #12033 this was called HaskellBug.hs

module T12033 where
tripleStoreToRuleSet :: v -> v
tripleStoreToRuleSet getAtom
 = makeTuple getAtom
 where
   makeTuple v = makeExpression v
   makeExpression :: _
   makeExpression _v = makeTuple getAtom
