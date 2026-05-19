//
//  EndTimeInputView.swift
//  WellTrack
//
//  Created by Gerald Gavin Lienardi on 19/05/26.
//
import SwiftUI

struct EndTimeInputView: View {

    let start: Date
    @Binding var end: Date

    var body: some View {
        DatePicker("End", selection: $end, in: start...)
    }
}
