{-# LANGUAGE ViewPatterns #-}

module Data.Generics.Any.Prelude where

import Prelude (fromInteger)

import Data.List ((!!))
import Data.Bool (Bool, (||))
import Data.Function (($))
import Data.Eq (Eq((==)))
import Prelude (error)

import Data.Generics.Any
import Data.Maybe


head :: AnyT [a] -> AnyT a
head (decompose -> ("(:)",[x,_])) = x
head _ = error "head: unexpected argument"

tail :: AnyT [a] -> AnyT [a]
tail (decompose -> ("(:)",[_,x])) = x
tail _ = error "tail: unexpected argument"

cons :: AnyT a -> AnyT [a] -> AnyT [a]
cons x y = compose y "(:)" [x,y]

uncons :: AnyT [a] -> Maybe (AnyT a, AnyT [a])
uncons x = case decompose x of
    ("[]",[]) -> Nothing
    ("(:)",[a,b]) -> Just (a,b)
    _ -> error "uncons: unexpected value"

null :: AnyT [a] -> Bool
null x | isList x = ctor x == "[]"
null _ = error "null: unexpected argument"

just_ :: AnyT (Maybe a) -> AnyT a -> AnyT (Maybe a)
just_ w x = compose w "Just" [x]

nil_ :: AnyT [a] -> AnyT [a]
nil_ w = compose w "[]" []

list_ :: AnyT [a] -> AnyT a -> AnyT [a]
list_ w x = cons x $ nil_ w

append :: AnyT [a] -> AnyT [a] -> AnyT [a]
append x y | typeOf x == typeOf y = f x y
    where f x' y' = case uncons x' of
                       Nothing -> y'
                       Just (a,b) -> cons a $ f b y'
append _ _ = error "append: unexpected arguments"

reverse :: AnyT [a] -> AnyT [a]
reverse xs | isList xs = rev xs (nil_ xs)
    where rev xs' acc = case uncons xs' of
                           Nothing -> acc
                           Just (x,xs'') -> rev xs'' (cons x acc)
reverse _ = error "reverse: unexpected argument"


isString x = typeName x == "[Char]"
-- GHC 9.6 changes from [] to List, so accept either
isList x = ts == "[]" || ts == "List"
    where ts = typeShell x
isMaybe x = typeShell x == "Maybe"
isTuple x = isJust $ readTupleType $ typeShell x

fromList w = children (compose0 w "(:)") !! 0
fromMaybe w = children (compose0 w "Just") !! 0
fromTuple w = children (compose0 w $ typeShell w)

unit :: AnyT ()
unit = Any ()

-- Could use a witness and avoid switching on the list of tuples, but this
-- presents a nicer interface
tuple :: [Any] -> Any
tuple [] = unit
tuple [x] = x
-- $(2\7 tuple [$(1,$ Any x$)] = Any ($(1,$ x$)))
tuple [Any x1,Any x2] = Any (x1,x2)
tuple [Any x1,Any x2,Any x3] = Any (x1,x2,x3)
tuple [Any x1,Any x2,Any x3,Any x4] = Any (x1,x2,x3,x4)
tuple [Any x1,Any x2,Any x3,Any x4,Any x5] = Any (x1,x2,x3,x4,x5)
tuple [Any x1,Any x2,Any x3,Any x4,Any x5,Any x6] = Any (x1,x2,x3,x4,x5,x6)
tuple [Any x1,Any x2,Any x3,Any x4,Any x5,Any x6,Any x7] = Any (x1,x2,x3,x4,x5,x6,x7)
tuple _ = error "Data.Generics.Any: Tuples of 8 elements or more are not supported by Data.Data"
