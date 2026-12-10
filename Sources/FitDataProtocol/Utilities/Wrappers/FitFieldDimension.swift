//
//  FitFieldDimension.swift
//  FitDataProtocol
//
//  Created by Kevin Hoogheem on 12/14/19.
//
//  Permission is hereby granted, free of charge, to any person obtaining a copy
//  of this software and associated documentation files (the "Software"), to deal
//  in the Software without restriction, including without limitation the rights
//  to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
//  copies of the Software, and to permit persons to whom the Software is
//  furnished to do so, subject to the following conditions:
//
//  The above copyright notice and this permission notice shall be included in
//  all copies or substantial portions of the Software.
//
//  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
//  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
//  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
//  AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
//  LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
//  OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
//  THE SOFTWARE.

import Foundation

/// FitFieldUnit
///
/// Properpty Wrapper for Standard FIT Fields wrapped in a `Measurement<Dimension>`
@propertyWrapper
public struct FitFieldDimension<U: Dimension>: FieldWrapper {
    public typealias Value = Measurement<U>
    
    /// Message whose field storage this wrapper reads and writes, set in the message's `init()`
    ///
    /// The wrapper is a value stored inside its message, so a message allocates no object per field.
    /// The reference stays weak: a copy obtained through `$field` that outlives its message reads nil.
    weak internal var owner: FitMessage?

    /// Base Type
    private(set) public var base: BaseTypeData
    
    /// Field Number
    private(set) public var fieldNumber: UInt8
    
    /// Unit Type
    private(set) public var unitType: U

    /// Wrapped Value
    public var wrappedValue: Value? {
        get {
            let fieldData = owner?.fieldDataDict[self.fieldNumber]
            guard let data = fieldData else { return nil }

            if data.isValidForBaseType(self.base.type) {
                
                let value = self.base.type.decode(unit: self.unitType,
                                                  data: data,
                                                  resolution: base.resolution,
                                                  arch: owner?.architecture ?? .little)
                return value
            }

            return nil
        }
        nonmutating set {
            func failure() {
                // We remove these values
                owner?.fieldDataDict.removeValue(forKey: self.fieldNumber)
                owner?.fieldDict.removeValue(forKey: self.fieldNumber)
            }
            
            if var value = newValue {
                value = value.converted(to: self.unitType)
                
                if value.value.isValidForBaseType(base.type) {
                    let result = base.type.encodedResolution(value: value.value, resolution: base.resolution)
                    switch result {
                    case .success(let data):
                        owner?.fieldDataDict[self.fieldNumber] = data
                        let def = FieldDefinition(fieldDefinitionNumber: self.fieldNumber, type: self.base)
                        owner?.fieldDict[self.fieldNumber] = def
                        return
                        
                    case .failure(_):
                        failure()
                    }
                }
                
            }
            
            failure()
        }
    }

    /// Projected Value
    public var projectedValue: FitFieldDimension<U> { self }

    public init(base: BaseTypeData, fieldNumber: UInt8, unit: U) {
        self.base = base
        self.fieldNumber = fieldNumber
        self.unitType = unit
    }
}

/// FitFieldDimensionArray
///
/// Property Wrapper for FIT array fields whose elements are a `Measurement<Dimension>`
///
/// Every element is encoded with the base type of the field, so a field of N elements is declared with
/// a size of N times the base type size. A field size is one byte, so an array can not exceed 255 bytes.
@propertyWrapper
public struct FitFieldDimensionArray<U: Dimension>: FieldWrapper {
    public typealias Value = [Measurement<U>]

    /// Message whose field storage this wrapper reads and writes, set in the message's `init()`
    ///
    /// The wrapper is a value stored inside its message, so a message allocates no object per field.
    /// The reference stays weak: a copy obtained through `$field` that outlives its message reads nil.
    weak internal var owner: FitMessage?

    /// Base Type of one element
    private(set) public var base: BaseTypeData

    /// Field Number
    private(set) public var fieldNumber: UInt8

    /// Unit Type
    private(set) public var unitType: U

    /// Wrapped Value
    ///
    /// Reads every element the field holds. An element holding the base type's invalid value reads as zero,
    /// so the position of the remaining elements is kept; a field holding only invalid elements reads nil.
    /// Writing an empty array, or an array with an element that can not be encoded, removes the field.
    public var wrappedValue: Value? {
        get {
            guard let data = owner?.fieldDataDict[self.fieldNumber] else { return nil }

            let elementSize = Int(self.base.type.dataSize)
            let count = data.count / elementSize
            guard count > 0 else { return nil }

            let arch = owner?.architecture ?? .little
            var values = [Measurement<U>]()
            values.reserveCapacity(count)
            var hasValidElement = false

            for index in 0..<count {
                let start = data.startIndex + index * elementSize
                let element = data.subdata(in: start..<(start + elementSize))

                if element.isValidForBaseType(self.base.type),
                   let value = self.base.type.decode(unit: self.unitType,
                                                     data: element,
                                                     resolution: base.resolution,
                                                     arch: arch) {
                    values.append(value)
                    hasValidElement = true
                } else {
                    values.append(Measurement(value: 0, unit: self.unitType))
                }
            }

            return hasValidElement ? values : nil
        }
        nonmutating set {
            func failure() {
                // We remove these values
                owner?.fieldDataDict.removeValue(forKey: self.fieldNumber)
                owner?.fieldDict.removeValue(forKey: self.fieldNumber)
            }

            guard let values = newValue, values.isEmpty == false else {
                failure()
                return
            }

            var data = Data()
            data.reserveCapacity(values.count * Int(self.base.type.dataSize))

            for element in values {
                let value = element.converted(to: self.unitType)

                guard value.value.isValidForBaseType(base.type),
                      case .success(let encoded) = base.type.encodedResolution(value: value.value, resolution: base.resolution) else {
                    failure()
                    return
                }

                data.append(encoded)
            }

            // A field size is one byte, so a longer array can not be encoded
            guard let size = UInt8(exactly: data.count) else {
                failure()
                return
            }

            owner?.fieldDataDict[self.fieldNumber] = data
            owner?.fieldDict[self.fieldNumber] = FieldDefinition(fieldDefinitionNumber: self.fieldNumber,
                                                                 size: size,
                                                                 type: self.base)
        }
    }

    /// Projected Value
    public var projectedValue: FitFieldDimensionArray<U> { self }

    public init(base: BaseTypeData, fieldNumber: UInt8, unit: U) {
        self.base = base
        self.fieldNumber = fieldNumber
        self.unitType = unit
    }
}
