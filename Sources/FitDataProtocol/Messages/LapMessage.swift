//
//  LapMessage.swift
//  FitDataProtocol
//
//  Created by Kevin Hoogheem on 10/12/18.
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
import DataDecoder
import AntMessageProtocol
import FitnessUnits

/// FIT Lap Message
@available(swift 4.2)
@available(iOS 10.0, tvOS 10.0, watchOS 3.0, OSX 10.12, *)
open class LapMessage: FitMessage {
    
    /// FIT Message Global Number
    public override class func globalMessageNumber() -> UInt16 { return 19 }
    
    /// Event
    @FitField(base: BaseTypeData(type: .enumtype, resolution: Resolution(scale: 1.0, offset: 0.0)),
              fieldNumber: 0)
    private(set) public var event: Event?
    
    /// Event Type
    @FitField(base: BaseTypeData(type: .enumtype, resolution: Resolution(scale: 1.0, offset: 0.0)),
              fieldNumber: 1)
    private(set) public var eventType: EventType?
    
    /// Start Time
    @FitFieldTime(base: BaseTypeData(type: .uint32, resolution: Resolution(scale: 1.0, offset: 0.0)),
                  fieldNumber: 2, local: false)
    private(set) public var startTime: FitTime?
    
    /// Position in Latitude
    @FitFieldDimension(base: BaseTypeData(type: .sint32, resolution: Resolution(scale: 1.0, offset: 0.0)),
                       fieldNumber: 3,
                       unit: UnitAngle.garminSemicircle)
    private var startLatitude: Measurement<UnitAngle>?
    
    /// Position in Longitude
    @FitFieldDimension(base: BaseTypeData(type: .sint32, resolution: Resolution(scale: 1.0, offset: 0.0)),
                       fieldNumber: 4,
                       unit: UnitAngle.garminSemicircle)
    private var startLongitude: Measurement<UnitAngle>?
    
    /// Start Position
    private(set) public var startPosition: Position? {
        get {
            return Position(latitude: self.startLatitude, longitude: self.startLongitude)
        }
        set {
            self.startLatitude = newValue?.latitude
            self.startLongitude = newValue?.longitude
        }
    }
    
    /// Position in Latitude
    @FitFieldDimension(base: BaseTypeData(type: .sint32, resolution: Resolution(scale: 1.0, offset: 0.0)),
                       fieldNumber: 5,
                       unit: UnitAngle.garminSemicircle)
    private var endLatitude: Measurement<UnitAngle>?
    
    /// Position in Longitude
    @FitFieldDimension(base: BaseTypeData(type: .sint32, resolution: Resolution(scale: 1.0, offset: 0.0)),
                       fieldNumber: 6,
                       unit: UnitAngle.garminSemicircle)
    private var endLongitude: Measurement<UnitAngle>?
    
    /// End Position
    private(set) public var endPosition: Position? {
        get {
            return Position(latitude: self.endLatitude, longitude: self.endLongitude)
        }
        set {
            self.endLatitude = newValue?.latitude
            self.endLongitude = newValue?.longitude
        }
    }
    
    /// Total Elapsed Time
    ///
    /// Includes pauses
    @FitFieldDimension(base: BaseTypeData(type: .uint32, resolution: Resolution(scale: 1000.0, offset: 0.0)),
                       fieldNumber: 7,
                       unit: UnitDuration.seconds)
    private(set) public var totalElapsedTime: Measurement<UnitDuration>?
    
    /// Total Timer Time
    ///
    /// Excludes pauses
    @FitFieldDimension(base: BaseTypeData(type: .uint32, resolution: Resolution(scale: 1000.0, offset: 0.0)),
                       fieldNumber: 8,
                       unit: UnitDuration.seconds)
    private(set) public var totalTimerTime: Measurement<UnitDuration>?
    
    /// Total Distance
    @FitFieldDimension(base: BaseTypeData(type: .uint32, resolution: Resolution(scale: 100.0, offset: 0.0)),
                       fieldNumber: 9,
                       unit: UnitLength.meters)
    private(set) public var totalDistance: Measurement<UnitLength>?
    
    /// Total Cycles
    @FitFieldUnit(base: BaseTypeData(type: .uint32, resolution: Resolution(scale: 1.0, offset: 0.0)),
                  fieldNumber: 10,
                  unit: UnitCount.cycles)
    private(set) public var totalCycles: Measurement<UnitCount>?
    
    /// Total Calories
    @FitFieldDimension(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 1.0, offset: 0.0)),
                       fieldNumber: 11,
                       unit: UnitEnergy.kilocalories)
    private(set) public var totalCalories: Measurement<UnitEnergy>?
    
    /// Total Fat Calories
    @FitFieldDimension(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 1.0, offset: 0.0)),
                       fieldNumber: 12,
                       unit: UnitEnergy.kilocalories)
    private(set) public var totalFatCalories: Measurement<UnitEnergy>?
    
    @FitFieldDimension(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 1000.0, offset: 0.0)),
                       fieldNumber: 13,
                       unit: UnitSpeed.metersPerSecond)
    private var _averageSpeed: Measurement<UnitSpeed>?
    
    @FitFieldDimension(base: BaseTypeData(type: .uint32, resolution: Resolution(scale: 1000.0, offset: 0.0)),
                       fieldNumber: 110,
                       unit: UnitSpeed.metersPerSecond)
    private var enhancedAvgSpeed: Measurement<UnitSpeed>?
    
    /// Average Speed
    private(set) public var averageSpeed: Measurement<UnitSpeed>? {
        get {
            return preferredField(preferred: self.enhancedAvgSpeed, fallbakck: self._averageSpeed)
        }
        set {
            self.enhancedAvgSpeed = newValue
            self._averageSpeed = uint16FieldValue(newValue, for: self.$_averageSpeed)
        }
    }
    
    @FitFieldDimension(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 1000.0, offset: 0.0)),
                       fieldNumber: 14,
                       unit: UnitSpeed.metersPerSecond)
    private var _maximumSpeed: Measurement<UnitSpeed>?
    
    @FitFieldDimension(base: BaseTypeData(type: .uint32, resolution: Resolution(scale: 1000.0, offset: 0.0)),
                       fieldNumber: 111,
                       unit: UnitSpeed.metersPerSecond)
    private var enhancedMaximumSpeed: Measurement<UnitSpeed>?
    
    /// Maximum Speed
    private(set) public var maximumSpeed: Measurement<UnitSpeed>? {
        get {
            return preferredField(preferred: self.enhancedMaximumSpeed, fallbakck: self._maximumSpeed)
        }
        set {
            self.enhancedMaximumSpeed = newValue
            self._maximumSpeed = uint16FieldValue(newValue, for: self.$_maximumSpeed)
        }
    }
    
    /// Average Heart Rate
    @FitFieldUnit(base: BaseTypeData(type: .uint8, resolution: Resolution(scale: 1.0, offset: 0.0)),
                  fieldNumber: 15,
                  unit: UnitCadence.beatsPerMinute)
    private(set) public var averageHeartRate: Measurement<UnitCadence>?
    
    /// Maximum Heart Rate
    @FitFieldUnit(base: BaseTypeData(type: .uint8, resolution: Resolution(scale: 1.0, offset: 0.0)),
                  fieldNumber: 16,
                  unit: UnitCadence.beatsPerMinute)
    private(set) public var maximumHeartRate: Measurement<UnitCadence>?
    
    /// Average Cadence
    ///
    /// If nil you can use totalCycles / totalTimerTime
    @FitFieldUnit(base: BaseTypeData(type: .uint8, resolution: Resolution(scale: 1.0, offset: 0.0)),
                  fieldNumber: 17,
                  unit: UnitCadence.revolutionsPerMinute)
    private(set) public var averageCadence: Measurement<UnitCadence>?
    
    /// Maximum Cadence
    @FitFieldUnit(base: BaseTypeData(type: .uint8, resolution: Resolution(scale: 1.0, offset: 0.0)),
                  fieldNumber: 18,
                  unit: UnitCadence.revolutionsPerMinute)
    private(set) public var maximumCadence: Measurement<UnitCadence>?
    
    /// Average Power
    ///
    /// If nil you can use totalPower / totalTimerTime
    @FitFieldDimension(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 1.0, offset: 0.0)),
                       fieldNumber: 19,
                       unit: UnitPower.watts)
    private(set) public var averagePower: Measurement<UnitPower>?
    
    /// Maximum Power
    @FitFieldDimension(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 1.0, offset: 0.0)),
                       fieldNumber: 20,
                       unit: UnitPower.watts)
    private(set) public var maximumPower: Measurement<UnitPower>?
    
    /// Total Ascent
    @FitFieldDimension(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 1.0, offset: 0.0)),
                       fieldNumber: 21,
                       unit: UnitLength.meters)
    private(set) public var totalAscent: Measurement<UnitLength>?
    
    /// Total Descent
    @FitFieldDimension(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 1.0, offset: 0.0)),
                       fieldNumber: 22,
                       unit: UnitLength.meters)
    private(set) public var totalDescent: Measurement<UnitLength>?
    
    /// Intensity Level
    @FitField(base: BaseTypeData(type: .enumtype, resolution: Resolution(scale: 1.0, offset: 0.0)),
              fieldNumber: 23)
    private(set) public var intensity: Intensity?
    
    /// Lap Trigger
    @FitField(base: BaseTypeData(type: .enumtype, resolution: Resolution(scale: 1.0, offset: 0.0)),
              fieldNumber: 24)
    private(set) public var lapTrigger: LapTrigger?
    
    /// Sport
    @FitField(base: BaseTypeData(type: .enumtype, resolution: Resolution(scale: 1.0, offset: 0.0)),
              fieldNumber: 25)
    private(set) public var sport: Sport?
    
    /// Event Group
    @FitField(base: BaseTypeData(type: .uint8, resolution: Resolution(scale: 1.0, offset: 0.0)),
              fieldNumber: 26)
    private(set) public var eventGroup: UInt8?
    
    /// Number of Lengths
    ///
    /// Number of lengths of swim pool
    @FitFieldUnit(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 1.0, offset: 0.0)),
                  fieldNumber: 32,
                  unit: UnitCount.lengths)
    private(set) public var lengths: Measurement<UnitCount>?
    
    /// Normalized Power
    @FitFieldDimension(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 1.0, offset: 0.0)),
                       fieldNumber: 33,
                       unit: UnitPower.watts)
    private(set) public var normalizedPower: Measurement<UnitPower>?
    
    /// Left Right Balance scaled by 100
    @FitField(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 1.0, offset: 0.0)),
              fieldNumber: 34)
    private(set) public var leftRightBalance: LeftRightBalance100?
    
    /// First Length Index
    @FitField(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 1.0, offset: 0.0)),
              fieldNumber: 35)
    private(set) public var firstLengthIndex: UInt16?
    
    /// Average Stroke Distance
    @FitFieldDimension(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 100.0, offset: 0.0)),
                       fieldNumber: 37,
                       unit: UnitLength.meters)
    private(set) public var averageStrokeDistance: Measurement<UnitLength>?
    
    /// Swim Stroke
    @FitField(base: BaseTypeData(type: .enumtype, resolution: Resolution(scale: 1.0, offset: 0.0)),
              fieldNumber: 38)
    private(set) public var swimStroke: SwimStroke?
    
    /// Sub Sport
    @FitField(base: BaseTypeData(type: .enumtype, resolution: Resolution(scale: 1.0, offset: 0.0)),
              fieldNumber: 39)
    private(set) public var subSport: SubSport?
    
    /// Number of Active Lengths
    ///
    /// Number of active lengths of swim pool
    @FitFieldUnit(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 1.0, offset: 0.0)),
                  fieldNumber: 40,
                  unit: UnitCount.lengths)
    private(set) public var activeLengths: Measurement<UnitCount>?
    
    /// Total Work
    @FitFieldDimension(base: BaseTypeData(type: .uint32, resolution: Resolution(scale: 1.0, offset: 0.0)),
                       fieldNumber: 41,
                       unit: UnitEnergy.joules)
    private(set) public var totalWork: Measurement<UnitEnergy>?
    
    @FitFieldDimension(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 5.0, offset: 500.0)),
                       fieldNumber: 42,
                       unit: UnitLength.meters)
    private var _averageAltitude: Measurement<UnitLength>?
    
    @FitFieldDimension(base: BaseTypeData(type: .uint32, resolution: Resolution(scale: 5.0, offset: 500.0)),
                       fieldNumber: 112,
                       unit: UnitLength.meters)
    private var enhancedAverageAltitude: Measurement<UnitLength>?
    
    /// Average Altitude
    private(set) public var averageAltitude: Measurement<UnitLength>? {
        get {
            return preferredField(preferred: self.enhancedAverageAltitude, fallbakck: self._averageAltitude)
        }
        set {
            self.enhancedAverageAltitude = newValue
            self._averageAltitude = uint16FieldValue(newValue, for: self.$_averageAltitude)
        }
    }
    
    @FitFieldDimension(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 5.0, offset: 500.0)),
                       fieldNumber: 43,
                       unit: UnitLength.meters)
    private var _maximumAltitude: Measurement<UnitLength>?
    
    @FitFieldDimension(base: BaseTypeData(type: .uint32, resolution: Resolution(scale: 5.0, offset: 500.0)),
                       fieldNumber: 114,
                       unit: UnitLength.meters)
    private var enhancedMaximumAltitude: Measurement<UnitLength>?
    
    /// Maximum Altitude
    private(set) public var maximumAltitude: Measurement<UnitLength>? {
        get {
            return preferredField(preferred: self.enhancedMaximumAltitude, fallbakck: self._maximumAltitude)
        }
        set {
            self.enhancedMaximumAltitude = newValue
            self._maximumAltitude = uint16FieldValue(newValue, for: self.$_maximumAltitude)
        }
    }
    
    /// GPS Accuracy
    @FitFieldDimension(base: BaseTypeData(type: .uint8, resolution: Resolution(scale: 1.0, offset: 0.0)),
                       fieldNumber: 44,
                       unit: UnitLength.meters)
    private(set) public var gpsAccuracy: Measurement<UnitLength>?
    
    /// Average Grade
    @FitFieldUnit(base: BaseTypeData(type: .sint16, resolution: Resolution(scale: 100.0, offset: 0.0)),
                  fieldNumber: 45,
                  unit: UnitPercent.percent)
    private(set) public var averageGrade: Measurement<UnitPercent>?
    
    /// Average Positive Grade
    @FitFieldUnit(base: BaseTypeData(type: .sint16, resolution: Resolution(scale: 100.0, offset: 0.0)),
                  fieldNumber: 46,
                  unit: UnitPercent.percent)
    private(set) public var averagePositiveGrade: Measurement<UnitPercent>?
    
    /// Average Negitive Grade
    @FitFieldUnit(base: BaseTypeData(type: .sint16, resolution: Resolution(scale: 100.0, offset: 0.0)),
                  fieldNumber: 47,
                  unit: UnitPercent.percent)
    private(set) public var averageNegitiveGrade: Measurement<UnitPercent>?
    
    /// Maximum Positive Grade
    @FitFieldUnit(base: BaseTypeData(type: .sint16, resolution: Resolution(scale: 100.0, offset: 0.0)),
                  fieldNumber: 48,
                  unit: UnitPercent.percent)
    private(set) public var maximumPositiveGrade: Measurement<UnitPercent>?
    
    /// Maximum Negitive Grade
    @FitFieldUnit(base: BaseTypeData(type: .sint16, resolution: Resolution(scale: 100.0, offset: 0.0)),
                  fieldNumber: 49,
                  unit: UnitPercent.percent)
    private(set) public var maximumNegitiveGrade: Measurement<UnitPercent>?
    
    /// Average Temperature
    @FitFieldDimension(base: BaseTypeData(type: .sint8, resolution: Resolution(scale: 1.0, offset: 0.0)),
                       fieldNumber: 50,
                       unit: UnitTemperature.celsius)
    private(set) public var averageTemperature: Measurement<UnitTemperature>?
    
    /// Maximum Temperature
    @FitFieldDimension(base: BaseTypeData(type: .sint8, resolution: Resolution(scale: 1.0, offset: 0.0)),
                       fieldNumber: 51,
                       unit: UnitTemperature.celsius)
    private(set) public var maximumTemperature: Measurement<UnitTemperature>?
    
    /// Total Moving Time
    @FitFieldDimension(base: BaseTypeData(type: .uint32, resolution: Resolution(scale: 1000.0, offset: 0.0)),
                       fieldNumber: 52,
                       unit: UnitDuration.seconds)
    private(set) public var totalMovingTime: Measurement<UnitDuration>?
    
    /// Average Positive Vertical Speed
    @FitFieldDimension(base: BaseTypeData(type: .sint16, resolution: Resolution(scale: 1000.0, offset: 0.0)),
                       fieldNumber: 53,
                       unit: UnitSpeed.metersPerSecond)
    private(set) public var averagePositiveVerticalSpeed: Measurement<UnitSpeed>?
    
    /// Average Negitive Vertical Speed
    @FitFieldDimension(base: BaseTypeData(type: .sint16, resolution: Resolution(scale: 1000.0, offset: 0.0)),
                       fieldNumber: 54,
                       unit: UnitSpeed.metersPerSecond)
    private(set) public var averageNegitiveVerticalSpeed: Measurement<UnitSpeed>?
    
    /// Maximum Positive Vertical Speed
    @FitFieldDimension(base: BaseTypeData(type: .sint16, resolution: Resolution(scale: 1000.0, offset: 0.0)),
                       fieldNumber: 55,
                       unit: UnitSpeed.metersPerSecond)
    private(set) public var maximumPositiveVerticalSpeed: Measurement<UnitSpeed>?
    
    /// Maximum Negitive Vertical Speed
    @FitFieldDimension(base: BaseTypeData(type: .sint16, resolution: Resolution(scale: 1000.0, offset: 0.0)),
                       fieldNumber: 56,
                       unit: UnitSpeed.metersPerSecond)
    private(set) public var maximumNegitiveVerticalSpeed: Measurement<UnitSpeed>?
    
    /// Time in HeartRate Zone
    ///
    /// One element per heart rate zone, in zone order
    @FitFieldDimensionArray(base: BaseTypeData(type: .uint32, resolution: Resolution(scale: 1000.0, offset: 0.0)),
                            fieldNumber: 57,
                            unit: UnitDuration.seconds)
    private(set) public var timeInHrZone: [Measurement<UnitDuration>]?
    
    /// Time in Speed Zone
    ///
    /// One element per speed zone, in zone order
    @FitFieldDimensionArray(base: BaseTypeData(type: .uint32, resolution: Resolution(scale: 1000.0, offset: 0.0)),
                            fieldNumber: 58,
                            unit: UnitDuration.seconds)
    private(set) public var timeInSpeedZone: [Measurement<UnitDuration>]?
    
    /// Time in Cadence Zone
    ///
    /// One element per cadence zone, in zone order
    @FitFieldDimensionArray(base: BaseTypeData(type: .uint32, resolution: Resolution(scale: 1000.0, offset: 0.0)),
                            fieldNumber: 59,
                            unit: UnitDuration.seconds)
    private(set) public var timeInCadenceZone: [Measurement<UnitDuration>]?
    
    /// Time in Power Zone
    ///
    /// One element per power zone, in zone order
    @FitFieldDimensionArray(base: BaseTypeData(type: .uint32, resolution: Resolution(scale: 1000.0, offset: 0.0)),
                            fieldNumber: 60,
                            unit: UnitDuration.seconds)
    private(set) public var timeInPowerZone: [Measurement<UnitDuration>]?
    
    /// Repetion Number
    @FitField(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 1.0, offset: 0.0)),
              fieldNumber: 61)
    private(set) public var repetionNumber: UInt16?
    
    @FitFieldDimension(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 5.0, offset: 500.0)),
                       fieldNumber: 62,
                       unit: UnitLength.meters)
    private var _minimumAltitude: Measurement<UnitLength>?
    
    @FitFieldDimension(base: BaseTypeData(type: .uint32, resolution: Resolution(scale: 5.0, offset: 500.0)),
                       fieldNumber: 113,
                       unit: UnitLength.meters)
    private var enhancedMinimumAltitude: Measurement<UnitLength>?
    
    /// Minimum Altitude
    private(set) public var minimumAltitude: Measurement<UnitLength>? {
        get {
            return preferredField(preferred: self.enhancedMinimumAltitude, fallbakck: self._minimumAltitude)
        }
        set {
            self.enhancedMinimumAltitude = newValue
            self._minimumAltitude = uint16FieldValue(newValue, for: self.$_minimumAltitude)
        }
    }
    
    /// Minimum Heart Rate
    @FitFieldUnit(base: BaseTypeData(type: .uint8, resolution: Resolution(scale: 1.0, offset: 0.0)),
                  fieldNumber: 63,
                  unit: UnitCadence.beatsPerMinute)
    private(set) public var minimumHeartRate: Measurement<UnitCadence>?
    
    /// Workout Step Index
    @FitField(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 1.0, offset: 0.0)),
              fieldNumber: 71)
    private(set) public var workoutStepIndex: MessageIndex?
    
    @FitField(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 1.0, offset: 0.0)),
              fieldNumber: 74)
    private var opponentScore: UInt16?
    
    @FitField(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 1.0, offset: 0.0)),
              fieldNumber: 83)
    private var playerScore: UInt16?
    
    /// Score Information
    ///
    /// Include Opponent Score, Player Score
    private(set) public var score: Score? {
        get {
            return Score(playerScore: self.playerScore, opponentScore: self.opponentScore)
        }
        set {
            self.playerScore = newValue?.playerScore
            self.opponentScore = newValue?.opponentScore
        }
    }
    
    /// Stroke Count
    @FitFieldUnit(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 1.0, offset: 0.0)),
                  fieldNumber: 75,
                  unit: UnitCount.counts)
    private(set) public var strokeCount: Measurement<UnitCount>?
    
    /// Zone Count
    @FitFieldUnit(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 1.0, offset: 0.0)),
                  fieldNumber: 76,
                  unit: UnitCount.counts)
    private(set) public var zoneCount: Measurement<UnitCount>?
    
    /// Average Vertical Oscillation
    @FitFieldDimension(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 10.0, offset: 0.0)),
                       fieldNumber: 77,
                       unit: UnitLength.millimeters)
    private(set) public var averageVerticalOscillation: Measurement<UnitLength>?
    
    @FitFieldUnit(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 100.0, offset: 0.0)),
                  fieldNumber: 78,
                  unit: UnitPercent.percent)
    private var avgStanceTimePercent: Measurement<UnitPercent>?
    
    @FitFieldDimension(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 10.0, offset: 0.0)),
                       fieldNumber: 79,
                       unit: UnitDuration.millisecond)
    private var avgStanceTimeDuration: Measurement<UnitDuration>?
    
    @FitFieldUnit(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 100.0, offset: 0.0)),
                  fieldNumber: 119,
                  unit: UnitPercent.percent)
    private var avgStanceTimeBalance: Measurement<UnitPercent>?
    
    /// Average Stance Time
    private(set) public var averageStanceTime: StanceTime? {
        get {
            return StanceTime(percent: self.avgStanceTimePercent,
                              time: self.avgStanceTimeDuration,
                              balance: self.avgStanceTimeBalance)
        }
        set {
            self.avgStanceTimePercent = newValue?.percent
            self.avgStanceTimeDuration = newValue?.time
            self.avgStanceTimeBalance = newValue?.balance
        }
    }
    
    /// Average Fractional Cadence
    @FitFieldUnit(base: BaseTypeData(type: .uint8, resolution: Resolution(scale: 128.0, offset: 0.0)),
                  fieldNumber: 80,
                  unit: UnitCadence.revolutionsPerMinute)
    private(set) public var averageFractionalCadence: Measurement<UnitCadence>?
    
    /// Maximum Fractional Cadence
    @FitFieldUnit(base: BaseTypeData(type: .uint8, resolution: Resolution(scale: 128.0, offset: 0.0)),
                  fieldNumber: 81,
                  unit: UnitCadence.revolutionsPerMinute)
    private(set) public var maximumFractionalCadence: Measurement<UnitCadence>?
    
    /// Total Fractional Cadence
    @FitFieldUnit(base: BaseTypeData(type: .uint8, resolution: Resolution(scale: 128.0, offset: 0.0)),
                  fieldNumber: 82,
                  unit: UnitCount.cycles)
    private(set) public var totalFractionalCadence: Measurement<UnitCount>?
    
    /// Average Total Hemoglobin Concentration
    @FitFieldDimension(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 100.0, offset: 0.0)),
                       fieldNumber: 84,
                       unit: UnitConcentrationMass.gramPerDeciliter)
    private(set) public var averageTotalHemoglobinConcentration: Measurement<UnitConcentrationMass>?
    
    /// Minimum Total Hemoglobin Concentration
    @FitFieldDimension(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 100.0, offset: 0.0)),
                       fieldNumber: 85,
                       unit: UnitConcentrationMass.gramPerDeciliter)
    private(set) public var minimumTotalHemoglobinConcentration: Measurement<UnitConcentrationMass>?
    
    /// Maximum Total Hemoglobin Concentration
    @FitFieldDimension(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 100.0, offset: 0.0)),
                       fieldNumber: 86,
                       unit: UnitConcentrationMass.gramPerDeciliter)
    private(set) public var maximumTotalHemoglobinConcentration: Measurement<UnitConcentrationMass>?
    
    /// Average Saturated Hemoglobin Percent
    @FitFieldUnit(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 10.0, offset: 0.0)),
                  fieldNumber: 87,
                  unit: UnitPercent.percent)
    private(set) public var averageSaturatedHemoglobinPercent: Measurement<UnitPercent>?
    
    /// Minimum Saturated Hemoglobin Percent
    @FitFieldUnit(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 10.0, offset: 0.0)),
                  fieldNumber: 88,
                  unit: UnitPercent.percent)
    private var minimumSaturatedHemoglobinPercent: Measurement<UnitPercent>?
    
    /// Maximum Saturated Hemoglobin Percent
    @FitFieldUnit(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 10.0, offset: 0.0)),
                  fieldNumber: 89,
                  unit: UnitPercent.percent)
    private var maximumSaturatedHemoglobinPercent: Measurement<UnitPercent>?
    
    /// Saturated Hemoglobin Percent
    private(set) public var saturatedHemoglobinPercent: HemoglobinPercent? {
        get {
            return HemoglobinPercent(minimum: self.minimumSaturatedHemoglobinPercent,
                                     maximum: self.maximumSaturatedHemoglobinPercent)
        }
        set {
            self.minimumSaturatedHemoglobinPercent = newValue?.minimum
            self.maximumSaturatedHemoglobinPercent = newValue?.maximum
        }
    }

    @FitFieldUnit(base: BaseTypeData(type: .uint8, resolution: Resolution(scale: 2.0, offset: 0.0)),
                  fieldNumber: 91,
                  unit: UnitPercent.percent)
    private var avgLeftTorqueEffectiveness: Measurement<UnitPercent>?
    
    @FitFieldUnit(base: BaseTypeData(type: .uint8, resolution: Resolution(scale: 2.0, offset: 0.0)),
                  fieldNumber: 92,
                  unit: UnitPercent.percent)
    private var avgRightTorqueEffectiveness: Measurement<UnitPercent>?
    
    /// Average Torque Effectiveness
    private(set) public var averageTorqueEffectiveness: TorqueEffectiveness? {
        get {
            return TorqueEffectiveness(left: self.avgLeftTorqueEffectiveness, right: self.avgRightTorqueEffectiveness)
        }
        set {
            self.avgLeftTorqueEffectiveness = newValue?.left
            self.avgRightTorqueEffectiveness = newValue?.right
        }
    }
    
    @FitFieldUnit(base: BaseTypeData(type: .uint8, resolution: Resolution(scale: 2.0, offset: 0.0)),
                  fieldNumber: 93,
                  unit: UnitPercent.percent)
    private var avgLeftPedalSmoothness: Measurement<UnitPercent>?
    
    @FitFieldUnit(base: BaseTypeData(type: .uint8, resolution: Resolution(scale: 2.0, offset: 0.0)),
                  fieldNumber: 94,
                  unit: UnitPercent.percent)
    private var avgRightPedalSmoothness: Measurement<UnitPercent>?
    
    @FitFieldUnit(base: BaseTypeData(type: .uint8, resolution: Resolution(scale: 2.0, offset: 0.0)),
                  fieldNumber: 95,
                  unit: UnitPercent.percent)
    private var avgCombinedPedalSmoothness: Measurement<UnitPercent>?
    
    /// Average Pedal Smoothness
    private(set) public var averagePedalSmoothness: PedalSmoothness? {
        get {
            return PedalSmoothness(right: self.avgRightPedalSmoothness,
                                   left: self.avgLeftPedalSmoothness,
                                   combined: self.avgCombinedPedalSmoothness)
        }
        set {
            self.avgLeftPedalSmoothness = newValue?.left
            self.avgRightPedalSmoothness = newValue?.right
            self.avgCombinedPedalSmoothness = newValue?.combined
        }
    }
    
    /// Time Standing
    @FitFieldDimension(base: BaseTypeData(type: .uint32, resolution: Resolution(scale: 1000.0, offset: 0.0)),
                       fieldNumber: 98,
                       unit: UnitDuration.seconds)
    private(set) public var timeStanding: Measurement<UnitDuration>?
    
    /// Stand Count
    @FitField(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 1.0, offset: 0.0)),
              fieldNumber: 99)
    private(set) public var standCount: UInt16?
    
    /// Average Step Length
    @FitFieldDimension(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 10.0, offset: 0.0)),
                       fieldNumber: 120,
                       unit: UnitLength.millimeters)
    private(set) public var averageStepLength: Measurement<UnitLength>?
    
    /// Velocità Ascensionale Media
    ///
    /// VAM - Average Ascent Speed
    @FitFieldDimension(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 1000.0, offset: 0.0)),
                       fieldNumber: 121,
                       unit: UnitSpeed.metersPerSecond)
    private(set) public var averageAscentSpeed: Measurement<UnitSpeed>?
    
    /// Total Grit
    ///
    /// The grit score estimates how challenging a route could be for a cyclist
    /// in terms of time spent going over sharp turns or large grade slopes
    @FitFieldUnit(base: BaseTypeData(type: .float32, resolution: Resolution(scale: 1.0, offset: 0.0)),
                  fieldNumber: 149,
                  unit: UnitFitGrit.kiloGrit)
    private(set) public var totalGrit: Measurement<UnitFitGrit>?
    
    /// Total Flow
    ///
    /// The flow score estimates how long distance wise a cyclist deaccelerates over intervals
    /// where deacceleration is unnecessary such as smooth turns or small grade angle intervals
    @FitFieldUnit(base: BaseTypeData(type: .float32, resolution: Resolution(scale: 1.0, offset: 0.0)),
                  fieldNumber: 150,
                  unit: UnitFitFlow.flow)
    private(set) public var totalFlow: Measurement<UnitFitFlow>?
    
    /// Jump Count
    @FitFieldUnit(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 1.0, offset: 0.0)),
                  fieldNumber: 151,
                  unit: UnitCount.jumps)
    private(set) public var jumpCount: Measurement<UnitCount>?
    
    /// Average Grit
    ///
    /// The grit score estimates how challenging a route could be for a cyclist
    /// in terms of time spent going over sharp turns or large grade slopes
    @FitFieldUnit(base: BaseTypeData(type: .float32, resolution: Resolution(scale: 1.0, offset: 0.0)),
                  fieldNumber: 153,
                  unit: UnitFitGrit.kiloGrit)
    private(set) public var averageGrit: Measurement<UnitFitGrit>?
    
    /// Average Flow
    ///
    /// The flow score estimates how long distance wise a cyclist deaccelerates over intervals
    /// where deacceleration is unnecessary such as smooth turns or small grade angle intervals
    @FitFieldUnit(base: BaseTypeData(type: .float32, resolution: Resolution(scale: 1.0, offset: 0.0)),
                  fieldNumber: 154,
                  unit: UnitFitFlow.flow)
    private(set) public var averageFlow: Measurement<UnitFitFlow>?
    
    /// Timestamp
    ///
    /// Lap end time
    @FitFieldTime(base: BaseTypeData(type: .uint32, resolution: Resolution(scale: 1.0, offset: 0.0)),
                  fieldNumber: 253, local: false)
    private(set) public var timeStamp: FitTime?
    
    /// Message Index
    @FitField(base: BaseTypeData(type: .uint16, resolution: Resolution(scale: 1.0, offset: 0.0)),
              fieldNumber: 254)
    private(set) public var messageIndex: MessageIndex?
    
    public required init() {
        super.init()
        
        self._timeStamp.owner = self
        self._messageIndex.owner = self
        
        self._event.owner = self
        self._eventType.owner = self
        self._startTime.owner = self
        self._startLatitude.owner = self
        self._startLongitude.owner = self
        self._endLatitude.owner = self
        self._endLongitude.owner = self
        self._totalElapsedTime.owner = self
        self._totalTimerTime.owner = self
        self._totalDistance.owner = self
        self._totalCycles.owner = self
        self._totalCalories.owner = self
        self._totalFatCalories.owner = self
        self.__averageSpeed.owner = self
        self._enhancedAvgSpeed.owner = self
        self.__maximumSpeed.owner = self
        self._enhancedMaximumSpeed.owner = self
        self._averageHeartRate.owner = self
        self._maximumHeartRate.owner = self
        self._averageCadence.owner = self
        self._maximumCadence.owner = self
        self._averagePower.owner = self
        self._maximumPower.owner = self
        self._totalAscent.owner = self
        self._totalDescent.owner = self
        self._intensity.owner = self
        self._lapTrigger.owner = self
        self._sport.owner = self
        self._eventGroup.owner = self
        self._lengths.owner = self
        self._normalizedPower.owner = self
        self._leftRightBalance.owner = self
        self._firstLengthIndex.owner = self
        self._averageStrokeDistance.owner = self
        self._swimStroke.owner = self
        self._subSport.owner = self
        self._activeLengths.owner = self
        self.__averageAltitude.owner = self
        self._enhancedAverageAltitude.owner = self
        self.__maximumAltitude.owner = self
        self._enhancedMaximumAltitude.owner = self
        self._gpsAccuracy.owner = self
        self._averageGrade.owner = self
        self._averagePositiveGrade.owner = self
        self._averageNegitiveGrade.owner = self
        self._maximumPositiveGrade.owner = self
        self._maximumNegitiveGrade.owner = self
        self._averageTemperature.owner = self
        self._maximumTemperature.owner = self
        self._totalMovingTime.owner = self
        self._averagePositiveVerticalSpeed.owner = self
        self._averageNegitiveVerticalSpeed.owner = self
        self._maximumPositiveVerticalSpeed.owner = self
        self._maximumNegitiveVerticalSpeed.owner = self
        self._timeInHrZone.owner = self
        self._timeInSpeedZone.owner = self
        self._timeInCadenceZone.owner = self
        self._timeInPowerZone.owner = self
        self._repetionNumber.owner = self
        self.__minimumAltitude.owner = self
        self._enhancedMinimumAltitude.owner = self
        self._minimumHeartRate.owner = self
        self._workoutStepIndex.owner = self
        self._opponentScore.owner = self
        self._playerScore.owner = self
        self._strokeCount.owner = self
        self._zoneCount.owner = self
        self._averageVerticalOscillation.owner = self
        self._avgStanceTimePercent.owner = self
        self._avgStanceTimeDuration.owner = self
        self._avgStanceTimeBalance.owner = self
        self._averageFractionalCadence.owner = self
        self._averageTotalHemoglobinConcentration.owner = self
        self._minimumTotalHemoglobinConcentration.owner = self
        self._maximumTotalHemoglobinConcentration.owner = self
        self._averageSaturatedHemoglobinPercent.owner = self
        self._minimumSaturatedHemoglobinPercent.owner = self
        self._maximumSaturatedHemoglobinPercent.owner = self
        self._avgLeftTorqueEffectiveness.owner = self
        self._avgRightTorqueEffectiveness.owner = self
        self._avgLeftPedalSmoothness.owner = self
        self._avgRightPedalSmoothness.owner = self
        self._avgCombinedPedalSmoothness.owner = self
        self._timeStanding.owner = self
        self._standCount.owner = self
        self._averageStepLength.owner = self
        self._averageAscentSpeed.owner = self
        self._totalGrit.owner = self
        self._totalFlow.owner = self
        self._jumpCount.owner = self
        self._averageGrit.owner = self
        self._averageFlow.owner = self
    }
    
    public convenience init(timeStamp: FitTime? = nil,
                            messageIndex: MessageIndex? = nil,
                            event: Event? = nil,
                            eventType: EventType? = nil,
                            startTime: FitTime? = nil,
                            startPosition: Position? = nil,
                            endPosition: Position? = nil,
                            totalElapsedTime: Measurement<UnitDuration>? = nil,
                            totalTimerTime: Measurement<UnitDuration>? = nil,
                            totalDistance: Measurement<UnitLength>? = nil,
                            totalCycles: UInt32? = nil,
                            totalCalories: Measurement<UnitEnergy>? = nil,
                            totalFatCalories: Measurement<UnitEnergy>? = nil,
                            averageSpeed: Measurement<UnitSpeed>? = nil,
                            maximumSpeed: Measurement<UnitSpeed>? = nil,
                            averageHeartRate: UInt8? = nil,
                            maximumHeartRate: UInt8? = nil,
                            averageCadence: UInt8? = nil,
                            maximumCadence: UInt8? = nil,
                            averagePower: Measurement<UnitPower>? = nil,
                            maximumPower: Measurement<UnitPower>? = nil,
                            totalAscent: Measurement<UnitLength>? = nil,
                            totalDescent: Measurement<UnitLength>? = nil,
                            intensity: Intensity? = nil,
                            lapTrigger: LapTrigger? = nil,
                            sport: Sport? = nil,
                            subSport: SubSport? = nil,
                            eventGroup: UInt8? = nil,
                            lengths: UInt16? = nil,
                            normalizedPower: Measurement<UnitPower>? = nil,
                            leftRightBalance: LeftRightBalance100? = nil,
                            firstLengthIndex: UInt16? = nil,
                            averageStrokeDistance: Measurement<UnitLength>? = nil,
                            swimStroke: SwimStroke? = nil,
                            activeLengths: UInt16? = nil,
                            totalWork: Measurement<UnitEnergy>? = nil,
                            averageAltitude: Measurement<UnitLength>? = nil,
                            maximumAltitude: Measurement<UnitLength>? = nil,
                            gpsAccuracy: Measurement<UnitLength>? = nil,
                            averageGrade: Measurement<UnitPercent>? = nil,
                            averagePositiveGrade: Measurement<UnitPercent>? = nil,
                            averageNegitiveGrade: Measurement<UnitPercent>? = nil,
                            maximumPositiveGrade: Measurement<UnitPercent>? = nil,
                            maximumNegitiveGrade: Measurement<UnitPercent>? = nil,
                            averageTemperature: Measurement<UnitTemperature>? = nil,
                            maximumTemperature: Measurement<UnitTemperature>? = nil,
                            totalMovingTime: Measurement<UnitDuration>? = nil,
                            averagePositiveVerticalSpeed: Measurement<UnitSpeed>? = nil,
                            averageNegitiveVerticalSpeed: Measurement<UnitSpeed>? = nil,
                            maximumPositiveVerticalSpeed: Measurement<UnitSpeed>? = nil,
                            maximumNegitiveVerticalSpeed: Measurement<UnitSpeed>? = nil,
                            repetionNumber: UInt16? = nil,
                            minimumAltitude: Measurement<UnitLength>? = nil,
                            minimumHeartRate: UInt8? = nil,
                            workoutStepIndex: MessageIndex? = nil,
                            score: Score? = nil,
                            strokeCount: UInt16? = nil,
                            zoneCount: UInt16? = nil,
                            averageVerticalOscillation: Measurement<UnitLength>? = nil,
                            averageStanceTime: StanceTime? = nil,
                            averageSaturatedHemoglobinPercent: Measurement<UnitPercent>? = nil,
                            saturatedHemoglobinPercent: HemoglobinPercent? = nil,
                            averageTorqueEffectiveness: TorqueEffectiveness? = nil,
                            averagePedalSmoothness: PedalSmoothness? = nil,
                            timeStanding: Measurement<UnitDuration>? = nil,
                            standCount: UInt16? = nil,
                            averageStepLength: Measurement<UnitLength>? = nil,
                            averageAscentSpeed: Measurement<UnitSpeed>? = nil,
                            totalGrit: Measurement<UnitFitGrit>? = nil,
                            totalFlow: Measurement<UnitFitFlow>? = nil,
                            jumpCount: UInt16? = nil,
                            averageGrit: Measurement<UnitFitGrit>? = nil,
                            averageFlow: Measurement<UnitFitFlow>? = nil){
        self.init()
        
        self.timeStamp = timeStamp
        self.messageIndex = messageIndex
        self.event = event
        self.eventType = eventType
        self.startTime = startTime
        self.startPosition = startPosition
        self.endPosition = endPosition
        self.totalElapsedTime = totalElapsedTime
        self.totalTimerTime = totalTimerTime
        self.totalDistance = totalDistance
        if let totalCycles = totalCycles {
            self.totalCycles = Measurement(value: Double(totalCycles), unit: self.$totalCycles.unitType)
        }
        self.totalCalories = totalCalories
        self.totalFatCalories = totalFatCalories
        self.averageSpeed = averageSpeed
        self.maximumSpeed = maximumSpeed
        
        if let hr = averageHeartRate {
            self.averageHeartRate = Measurement(value: Double(hr), unit: self.$averageHeartRate.unitType)
        }
        
        if let hr = maximumHeartRate {
            self.maximumHeartRate = Measurement(value: Double(hr), unit: self.$maximumHeartRate.unitType)
        }
        
        if let cadence = averageCadence {
            self.averageCadence = Measurement(value: Double(cadence), unit: self.$averageCadence.unitType)
        }
        
        if let cadence = maximumCadence {
            self.maximumCadence = Measurement(value: Double(cadence), unit: self.$maximumCadence.unitType)
        }
        
        self.averagePower = averagePower
        self.maximumPower = maximumPower
        self.totalAscent = totalAscent
        self.totalDescent = totalDescent
        self.intensity = intensity
        self.lapTrigger = lapTrigger
        self.sport = sport
        self.subSport = subSport
        self.eventGroup = eventGroup
        
        if let lengths = lengths {
            self.lengths = Measurement(value: Double(lengths), unit: self.$lengths.unitType)
        }
        
        self.normalizedPower = normalizedPower
        self.leftRightBalance = leftRightBalance
        self.firstLengthIndex = firstLengthIndex
        self.averageStrokeDistance = averageStrokeDistance
        self.swimStroke = swimStroke
        
        if let activeLengths = activeLengths {
            self.activeLengths = Measurement(value: Double(activeLengths), unit: self.$activeLengths.unitType)
        }
        
        self.totalWork = totalWork
        self.averageAltitude = averageAltitude
        self.maximumAltitude = maximumAltitude
        self.gpsAccuracy = gpsAccuracy
        self.averageGrade = averageGrade
        self.averagePositiveGrade = averagePositiveGrade
        self.averageNegitiveGrade = averageNegitiveGrade
        self.maximumPositiveGrade = maximumPositiveGrade
        self.maximumNegitiveGrade = maximumNegitiveGrade
        self.averageTemperature = averageTemperature
        self.maximumTemperature = maximumTemperature
        self.totalMovingTime = totalMovingTime
        self.averagePositiveVerticalSpeed = averagePositiveVerticalSpeed
        self.averageNegitiveVerticalSpeed = averageNegitiveVerticalSpeed
        self.maximumPositiveVerticalSpeed = maximumPositiveVerticalSpeed
        self.maximumNegitiveVerticalSpeed = maximumNegitiveVerticalSpeed
        self.repetionNumber = repetionNumber
        self.minimumAltitude = minimumAltitude
        
        if let hr = minimumHeartRate {
            self.minimumHeartRate = Measurement(value: Double(hr), unit: self.$minimumHeartRate.unitType)
        }
        
        self.workoutStepIndex = workoutStepIndex
        self.score = score
        
        if let strokeCount = strokeCount {
            self.strokeCount = Measurement(value: Double(strokeCount), unit: self.$strokeCount.unitType)
        }
        
        if let zoneCount = zoneCount {
            self.zoneCount = Measurement(value: Double(zoneCount), unit: self.$zoneCount.unitType)
        }

        self.averageVerticalOscillation = averageVerticalOscillation
        self.averageStanceTime = averageStanceTime
        self.averageSaturatedHemoglobinPercent = averageSaturatedHemoglobinPercent
        self.saturatedHemoglobinPercent = saturatedHemoglobinPercent
        self.averageTorqueEffectiveness = averageTorqueEffectiveness
        self.averagePedalSmoothness = averagePedalSmoothness
        self.timeStanding = timeStanding
        self.standCount = standCount
        self.averageStepLength = averageStepLength
        self.averageAscentSpeed = averageAscentSpeed
        self.totalGrit = totalGrit
        self.totalFlow = totalFlow
        
        if let jumpCount = jumpCount {
            self.jumpCount = Measurement(value: Double(jumpCount), unit: self.$jumpCount.unitType)
        }
        
        self.averageGrit = averageGrit
        self.averageFlow = averageFlow
    }
    
    /// Decode Message Data into FitMessage
    ///
    /// - Parameters:
    ///   - fieldData: FileData
    ///   - definition: Definition Message
    /// - Returns: FitMessage Result
    override func decode(fieldData: FieldData, definition: DefinitionMessage) -> Result<FitMessage, FitDecodingError> {
        var testDecoder = DecodeData()
        
        var fieldDict: [UInt8: FieldDefinition] = [UInt8: FieldDefinition]()
        var fieldDataDict: [UInt8: Data] = [UInt8: Data]()
        
        for definition in definition.fieldDefinitions {
            let fieldData = testDecoder.decodeData(fieldData.fieldData, length: Int(definition.size))
            
            fieldDict[definition.fieldDefinitionNumber] = definition
            fieldDataDict[definition.fieldDefinitionNumber] = fieldData
        }
        
        let msg = LapMessage(fieldDict: fieldDict,
                             fieldDataDict: fieldDataDict,
                             architecture: definition.architecture)
        
        let devData = self.decodeDeveloperData(data: fieldData, definition: definition)
        msg.developerData = devData.isEmpty ? nil : devData
        
        return .success(msg)
    }
    
    /// Encodes the Definition Message for FitMessage
    ///
    /// - Parameters:
    ///   - fileType: FileType
    ///   - dataValidityStrategy: Validity Strategy
    /// - Returns: DefinitionMessage Result
    internal override func encodeDefinitionMessage(fileType: FileType?, dataValidityStrategy: FitFileEncoder.ValidityStrategy) -> Result<DefinitionMessage, FitEncodingError> {
        
        do {
            try validateMessage(fileType: fileType, dataValidityStrategy: dataValidityStrategy)
        } catch let error as FitEncodingError {
            return.failure(error)
        } catch {
            return.failure(FitEncodingError.fileType(error.localizedDescription))
        }
        
        let fields = self.fieldDict.sorted { $0.key < $1.key }.map { $0.value }
        
        guard fields.isEmpty == false else { return.failure(self.encodeNoPropertiesAvailable()) }
        
        let defMessage = DefinitionMessage(architecture: .little,
                                           globalMessageNumber: Self.globalMessageNumber(),
                                           fields: UInt8(fields.count),
                                           fieldDefinitions: fields,
                                           developerFieldDefinitions: [DeveloperFieldDefinition]())
        
        return.success(defMessage)
    }
    
    /// Encodes the Message into Data
    ///
    /// - Parameters:
    ///   - localMessageType: Message Number, that matches the defintions header number
    ///   - definition: DefinitionMessage
    /// - Returns: Data Result
    internal override func encode(localMessageType: UInt8, definition: DefinitionMessage) -> Result<Data, FitEncodingError> {
        
        guard definition.globalMessageNumber == type(of: self).globalMessageNumber() else  {
            return.failure(self.encodeWrongDefinitionMessage())
        }
        
        return self.encodeMessageFields(localMessageType: localMessageType)
    }
}

extension LapMessage: MessageValidator {
    
    /// Validate Message
    ///
    /// - Parameters:
    ///   - fileType: FileType the Message is being used in
    ///   - dataValidityStrategy: Data Validity Strategy
    /// - Throws: FitError
    internal func validateMessage(fileType: FileType?, dataValidityStrategy: FitFileEncoder.ValidityStrategy) throws {
        
        switch dataValidityStrategy {
        case .none:
        break // do nothing
        case .fileType:
            if fileType == FileType.activity {
                try validateActivity(isGarmin: false)
            }
        case .garminConnect:
            if fileType == FileType.activity {
                try validateActivity(isGarmin: true)
            }
        }
    }
    
    private func validateActivity(isGarmin: Bool) throws {
        
        let msg = isGarmin == true ? "GarminConnect" : "Activity Files"
        
        guard self.timeStamp != nil else {
            throw FitEncodingError.fileType("\(msg) require LapMessage to contain timeStamp, can not be nil")
        }
        
        guard self.event != nil else {
            throw FitEncodingError.fileType("\(msg) require LapMessage to contain event, can not be nil")
        }
        
        guard self.eventType != nil else {
            throw FitEncodingError.fileType("\(msg) require LapMessage to contain eventType, can not be nil")
        }
    }
}
