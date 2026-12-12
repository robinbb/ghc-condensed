{-# LANGUAGE CPP #-}
{-# LANGUAGE Unsafe #-}

module Protolude.Unsafe (
  unsafeHead,
  unsafeTail,
  unsafeInit,
  unsafeLast,
  unsafeFromJust,
  unsafeIndex,
  unsafeThrow,
  unsafeRead,
) where


import Protolude.Base (Int)

#if ( __GLASGOW_HASKELL__ >= 800 )
import Protolude.Base (HasCallStack)
#endif
import Data.Char (Char)
import Text.Read (Read, read)
import qualified Data.List as List
import qualified Data.Maybe as Maybe
import qualified Control.Exception as Exc
import Data.String (fromString)
import qualified Data.List.NonEmpty as NE
import Prelude (maybe, error, (.))

unsafeThrow :: Exc.Exception e => e -> a
unsafeThrow = Exc.throw

#if ( __GLASGOW_HASKELL__ >= 800 )
unsafeHead :: HasCallStack => [a] -> a
unsafeHead = (maybe (error "head: empty list") NE.head . NE.nonEmpty)

unsafeTail :: HasCallStack => [a] -> [a]
unsafeTail = (maybe (error "tail: empty list") NE.tail . NE.nonEmpty)

unsafeInit :: HasCallStack => [a] -> [a]
unsafeInit = (maybe (error "init: empty list") NE.init . NE.nonEmpty)

unsafeLast :: HasCallStack => [a] -> a
unsafeLast = (maybe (error "last: empty list") NE.last . NE.nonEmpty)

unsafeFromJust :: HasCallStack => Maybe.Maybe a -> a
unsafeFromJust = Maybe.fromJust

unsafeIndex :: HasCallStack => [a] -> Int -> a
unsafeIndex = (List.!!)

unsafeRead :: (HasCallStack, Read a) => [Char] -> a
unsafeRead = Text.Read.read
#endif


#if ( __GLASGOW_HASKELL__ < 800 )
unsafeHead :: [a] -> a
unsafeHead = (maybe (error "head: empty list") NE.head . NE.nonEmpty)

unsafeTail :: [a] -> [a]
unsafeTail = (maybe (error "tail: empty list") NE.tail . NE.nonEmpty)

unsafeInit :: [a] -> [a]
unsafeInit = (maybe (error "init: empty list") NE.init . NE.nonEmpty)

unsafeLast :: [a] -> a
unsafeLast = (maybe (error "last: empty list") NE.last . NE.nonEmpty)

unsafeFromJust :: Maybe.Maybe a -> a
unsafeFromJust = Maybe.fromJust

unsafeIndex :: [a] -> Int -> a
unsafeIndex = (List.!!)

unsafeRead :: Read a => [Char] -> a
unsafeRead = Text.Read.read
#endif
