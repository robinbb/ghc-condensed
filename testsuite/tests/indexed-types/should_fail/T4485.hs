{-# LANGUAGE Haskell2010 #-}
-- The behavior of type-inference and overlapping instances has changed
-- between GHC 6.12 and GHC 7.0 such that the following code
-- type-checks under 6.12, but not 7.0rc2. I assume this change has
-- something to do with the new type checker in GHC 7, but it is not
-- clear to me if this change in behavior is intended. Nor am I clear
-- how to achieve something similar to the old behavior. This is
-- preventing HSP (and by extension, happstack) from migrating to GHC
-- 7. I reported this earlier on the mailing lists, but I have further
-- simplified the test case here.

{-# LANGUAGE TypeFamilies
, UndecidableInstances
, GeneralizedNewtypeDeriving
  #-}
module XMLGenerator where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Function (($))
import Data.Functor (Functor(fmap))
import Control.Monad (Monad)
import Control.Applicative (Applicative(pure, (<*>)))
import Data.String (String)
import System.IO (IO)
import Prelude (type (~))
import Prelude (error)

newtype XMLGenT m a = XMLGenT (m a)
   deriving (Functor, Applicative, Monad)

class Monad m => XMLGen m where
 type XML m
 data Child m
 genElement :: String -> XMLGenT m (XML m)
 genElement = error "genElement: not implemented"

class XMLGen m => EmbedAsChild m c where
    asChild :: c -> XMLGenT m [Child m]
    asChild = error "asChild: not implemented"

instance {-# OVERLAPPING #-} (EmbedAsChild m c, m1 ~ m) => EmbedAsChild m (XMLGenT m1 c)

instance {-# OVERLAPPABLE #-} (XMLGen m,  XML m ~ x) => EmbedAsChild m x

data Xml = Xml
data IdentityT m a = IdentityT (m a)
instance Functor (IdentityT m) where
  fmap = error "fmap: not implemented"
instance Applicative (IdentityT m) where
  pure = error "pure: not implemented"
  (<*>) = error "<*>: not implemented"
instance Monad (IdentityT m) where
  (>>=) = error ">>=: not implemented"
instance XMLGen (IdentityT m) where
    type XML (IdentityT m) = Xml
    data Child (IdentityT m) = IdentityTChild

data Identity a = Identity a
instance Functor Identity where
  fmap = error "fmap: not implemented"
instance Applicative Identity where
  pure = error "pure: not implemented"
  (<*>) = error "<*>: not implemented"
instance Monad Identity where
  (>>=) = error ">>=: not implemented"

instance {-# OVERLAPPING #-} EmbedAsChild (IdentityT IO) (XMLGenT Identity ())

data FooBar = FooBar

instance {-# OVERLAPPING #-} EmbedAsChild (IdentityT IO) FooBar where
  asChild _b = asChild $ (genElement "foo")
  -- asChild :: FooBar -> XMLGenT (XMLGenT (IdentityT IO) [Child (IdentityT IO)])

{-     ---------- Deriving the constraints ----------
 asChild :: EmbedAsChild m c => c -> XMLGenT m [Child m]
 genElement :: XMLGen m => String -> XMLGenT m (XML m)

 Wanted: EmbedAsChild m c, with m = IdentityT IO
                                c = XMLGenT meta (XML meta)
         XMLGen meta

  ie     EmbedAsChild (IdentityT IO) (XMLGen meta (XML meta)
         XMLGen meta

We have instances
    EmbedAsChild (IdentityT IO) FooBar
    EmbedAsChild (IdentityT IO) (XMLGenT Identity ())
    EmbedAsChild m              (XMLGenT m1 c)
    EmbedAsChild m              x
-}
